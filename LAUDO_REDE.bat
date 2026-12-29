@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
set "ETAPAS_COLETA="

:: =========================================================
::  LAUDO COMPLETO DE REDE v%VER% - GPON/ONU/ONT/Wi-Fi 2.4G-5G
::  Criado por: Ronald
::  - Pede NOME DO TECNICO, minutos, extra IPv4 e extra IPv6
::  - Laudo com perda + ping MIN / MEDIO / MAX + diagnostico
::  - ENVIA TUDO PARA O TELEGRAM (texto + ZIP do laudo)
:: =========================================================

color 0A
set "AQUI=%~dp0"

:: +=======================================================+
::   VERSAO E ATUALIZACAO AUTOMATICA (GitHub)
::   Troque USUARIO e REPO pelos seus. Ramo: main.
:: +=======================================================+
:: +=======================================================+
::   >>> UNICO LUGAR PARA MUDAR A VERSAO <<<
::   Troque so este numero. Tudo abaixo se ajusta sozinho:
::   titulo, cabecalhos, telas e a checagem do GitHub.
:: +=======================================================+
set "VER=1100"
title LAUDO DE REDE v%VER% - por Ronald
set "VERSAO_LOCAL=%VER%"
set "RAW_BASE=https://raw.githubusercontent.com/baratavaat-wq/Ronald/main/"
set "URL_VERSAO=%RAW_BASE%versao.txt"
set "URL_SCRIPT=%RAW_BASE%LAUDO_REDE.bat"
set "URL_NOTAS=%RAW_BASE%novidades.txt"
:: pagina do repo no navegador (link manual) - derivada abaixo em tempo de execucao
set "URL_PAGINA="
set "CHECAR_UPDATE=sim"

:: +=======================================================+
::   TELEGRAM  -  token e chat ficam em config.ini
::   (ProgramData\LaudoRede) - nao apaga ao atualizar.
::   Na 1a execucao o script pergunta e salva.
:: +=======================================================+
set "CFG_DIR=%ProgramData%\LaudoRede"
set "CFG=%CFG_DIR%\config.ini"
set "TG_ENVIAR=sim"
set "TG_TOKEN="
set "TG_CHAT="
set "IA_KEY="


:: +=======================================================+
::   ABA 1  -  PING DO ROTEADOR            janela VERDE
::   ALVO  : automatico (gateway da rede) - nao mexe
::   MUDA  : LIMITE = ms para bipar como ping alto
::           60 padrao / 30 exigente / 100 tolerante
:: +=======================================================+
set "LIMITE_ROTEADOR=60"


:: +=======================================================+
::   ABA 2  -  PING INTERNET IPv4          janela AMARELA
::   MUDA  : ALVO   = IP ou site
::           8.8.8.8 Google / 1.1.1.1 Cloudflare
::           9.9.9.9 Quad9  / uol.com.br
::   MUDA  : LIMITE = ms para bipar como ping alto
:: +=======================================================+
set "ALVO_INTERNET=8.8.8.8"
set "LIMITE_INTERNET=120"


:: +=======================================================+
::   ABA 3  -  PING DO SERVIDOR            janela AZUL
::   MUDA  : ALVO   = servidor interno / da empresa
::           10.1.1.1 / 192.168.1.10 / 172.16.0.1 / srv.local
::   MUDA  : LIMITE = ms para bipar como ping alto
:: +=======================================================+
set "SERVIDOR=10.1.1.7"
set "LIMITE_SERVIDOR=120"


:: +=======================================================+
::   ABA 4  -  PING EXTRA IPv4             janela VERMELHA
::   ALVO  : NAO se edita aqui - o script PERGUNTA ao rodar
::   MUDA  : LIMITE = ms para bipar como ping alto
:: +=======================================================+
set "LIMITE_EXTRA=120"


:: +=======================================================+
::   ABA 5  -  PING IPv6                   janela BRANCA
::   So abre se a rede tiver IPv6 (testado no inicio)
::   MUDA  : ALVO   = google.com
::                    2001:4860:4860::8888 Google
::                    2606:4700:4700::1111 Cloudflare
::   MUDA  : LIMITE = ms para bipar como ping alto
:: +=======================================================+
set "ALVO_IPV6=google.com"
set "LIMITE_IPV6=120"


:: +=======================================================+
::   ABA 6  -  PING EXTRA IPv6             janela AZUL CLARO
::   ALVO  : NAO se edita aqui - o script PERGUNTA ao rodar
::   MUDA  : LIMITE = ms para bipar como ping alto
:: +=======================================================+
set "LIMITE_EXTRA_IPV6=120"


:: +=======================================================+
::   ABA 7  -  SPEEDTEST                   janela CIANO
::   MUDA  : INTERVALO = descanso apos o fim da rodada
::   MUDA  : NOME  = nome do .exe (aceita * curinga)
::   MUDA  : ARGS  = argumentos (vazio = nenhum)
:: +=======================================================+
set "INTERVALO_SPEED=185"
set "NOME_SPEED=speedtest.exe"
set "SPEEDARGS=--accept-license --accept-gdpr"

:: +=======================================================+
::   ABA 8  -  FAST                        janela ROSA
::   FAST_ATIVAR=sim volta a oferecer esta opcao ao tecnico.
::   MUDA  : INTERVALO = descanso apos o fim da rodada
::   MUDA  : NOME  = nome do .exe (aceita * curinga)
::   MUDA  : ARGS  = vazio = nenhum / -u = mede upload
:: +=======================================================+
set "FAST_ATIVAR=nao"
set "INTERVALO_FAST=30"
set "NOME_FAST=fast*windows_386*"
set "FASTARGS="


:: +=======================================================+
::   ABA 9  -  SEU SERVIDOR PROPRIO DE VELOCIDADE
::
::   ATENCAO - ONDE MEXER AGORA:
::   Os valores daqui de baixo sao so o PADRAO DE FABRICA.
::   Na primeira execucao o script grava tudo isso em
::       %ProgramData%\LaudoRede\velocidade.ini
::   e a partir dai le SEMPRE de la. Entao para mudar velocidade,
::   conexoes, juntos/alternado etc., edite o velocidade.ini com o
::   Bloco de Notas - nao este arquivo.
::   E o mesmo esquema do servidor.py com o config/config.json.
::   Motivo: quando o script se atualiza pelo GitHub, ele se
::   sobrescreve inteiro. O .ini fica de fora e os seus ajustes
::   sobrevivem. Mexer aqui so adianta ANTES da primeira execucao
::   (ou apague o .ini para ele ser criado de novo).
::
::   Testa a velocidade falando com o SEU servidor.py (o do zip).
::   O teste eh CONSTANTE: roda sem parar
::   ate o tempo do laudo acabar.
:: +=======================================================+
::   SRV_ATIVAR      sim = liga esta aba  /  nao = desliga (padrao)
::
::   SRV_PRECONFIG   sim = ja vem pronto (URL, login e senha abaixo);
::                         o tecnico so escolhe a velocidade.
::                   nao = nao vem nada pronto; o tecnico digita a
::                         URL, o login e a senha quando o script pedir.
::
::   SRV_PREFERENCIA ipv4  = usa so IPv4
::                   ipv6  = usa so IPv6
::                   ambos = tenta IPv4 e, se nao logar, cai pro IPv6
::
::   SRV_URL_IPV4    endereco por IPv4   ex http://200.10.1.5:8080
::   SRV_URL_IPV6    endereco por IPv6   ex http://[2804:abc::1]:8080
::                   deixe o texto SEU-IP se nao for usar aquele modo
::
::   SRV_LOGIN       usuario cadastrado no servidor
::   SRV_SENHA       senha desse usuario
::                   obs: em rede local ok, mas a senha aparece na tela;
::                   use senha simples, sem simbolos estranhos.
::
::   SRV_VELOCIDADE  velocidade de DOWNLOAD em Mbps  ex 300,
::                   ou a palavra  perguntar  para o tecnico digitar.
::                   o servidor limita ao teto do login, nunca passa disso.
::
::   SRV_VELOCIDADE_UP  mesma coisa, mas para o UPLOAD. so eh usada
::                   quando o upload entra no teste.
::
::   SRV_DIRECAO     download  = so baixando
::                   upload    = so enviando
::                   ambos     = usa os DOIS sentidos (veja SRV_MODO)
::                   perguntar = baixa sempre e OFERECE o upload ao
::                               tecnico na hora ("Testar UPLOAD tambem?")
::
::   SRV_MODO        so vale quando SRV_DIRECAO acaba em "ambos":
::                   alternado = um bloco de download, um de upload, na
::                               mesma janela. Cada sentido e medido
::                               LIMPO - um nao rouba banda do outro.
::                   juntos    = download e upload AO MESMO TEMPO, em
::                               duas janelas. Mostra o link com trafego
::                               nos dois sentidos: e assim que aparece
::                               bufferbloat e ONU sem folga de upstream.
::                               Cada sentido sai MENOR que sozinho -
::                               isso e esperado, nao e defeito.
::                   perguntar = o tecnico escolhe na hora.
::
::   SRV_BLOCO       segundos de cada volta no modo alternado (padrao 60)
::
::   SRV_CONEX_DL    conexoes ao mesmo tempo no DOWNLOAD (1 a 8)
::   SRV_CONEX_UP    conexoes ao mesmo tempo no UPLOAD   (1 a 8)
::                   1     = fluxo unico. E o mais parecido com baixar
::                           ou enviar UM arquivo. Da menos que a banda
::                           contratada quando a latencia e alta, e isso
::                           e normal.
::                   2 a 4 = uso geral, medida estavel. 4 e o padrao.
::                   5 a 8 = link rapido ou latencia alta, onde uma
::                           conexao so nao enche o cano.
::                   A velocidade pedida e DIVIDIDA entre as conexoes:
::                   4 conexoes de 400 Mbps sao 100 Mbps cada, e nao
::                   1600 Mbps no total.
::                   ou a palavra  perguntar  para o tecnico digitar.
:: +=======================================================+
set "SRV_ATIVAR=nao"
set "SRV_PRECONFIG=sim"
set "SRV_PREFERENCIA=ambos"
set "SRV_URL_IPV4=http://SEU-IP:8080"
set "SRV_URL_IPV6=http://SEU-IP:8080"
set "SRV_LOGIN="
set "SRV_SENHA="
set "SRV_VELOCIDADE=perguntar"
set "SRV_VELOCIDADE_UP=perguntar"
set "SRV_DIRECAO=perguntar"
set "SRV_MODO=perguntar"
set "SRV_BLOCO=60"
set "SRV_CONEX_DL=4"
set "SRV_CONEX_UP=4"

:: +=======================================================+
::   ABA PRINCIPAL  -  cronometro, voz e veredito
::   TEMPO : o script PERGUNTA os MINUTOS ao rodar.
::           O preenchimento e obrigatorio. ENTER repete a pergunta.
::   VOZ   : escolhida no inicio de cada teste
::   MUDA  : IPV6_NO_VEREDITO = 0 nao reprova / 1 reprova
::   MUDA  : TESTAR_IPV6 = auto / sim / nao
:: +=======================================================+
set "MINUTOS_RECOMENDADOS=20"
set "VOZ_MODO=nao"
set "PVOZ="
set "IPV6_NO_VEREDITO=0"
set "TESTAR_IPV6=auto"


:: #########################################################
::            DAQUI PARA BAIXO NAO PRECISA MEXER
:: #########################################################

for /f "delims=" %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm-ss"') do set "STAMP=%%i"
if not defined STAMP set "STAMP=sem_data"

call :CHECAR_ATUALIZACAO
set "PCONEXAO=%TEMP%\lr_conexao_%STAMP%_%RANDOM%_%RANDOM%.ps1"
echo try { >>"%PCONEXAO%"
echo     $ethernet = @() >>"%PCONEXAO%"
echo     $wifi = @() >>"%PCONEXAO%"
echo     foreach ($adapter in (Get-NetAdapter -Physical -ErrorAction Stop)) { >>"%PCONEXAO%"
echo         if ($adapter.Status -ne 'Up') { continue } >>"%PCONEXAO%"
echo         if ($adapter.NdisPhysicalMedium -in @(1,9) -or $adapter.InterfaceType -eq 71) { >>"%PCONEXAO%"
echo             $wifi += $adapter >>"%PCONEXAO%"
echo         } elseif ($adapter.NdisPhysicalMedium -eq 14 -or $adapter.InterfaceType -eq 6) { >>"%PCONEXAO%"
echo             $ethernet += $adapter >>"%PCONEXAO%"
echo         } >>"%PCONEXAO%"
echo     } >>"%PCONEXAO%"
echo     if ($ethernet.Count -gt 0 -and $wifi.Count -gt 0) { 'CABO_WIFI'; exit } >>"%PCONEXAO%"
echo     if (($ethernet.Count + $wifi.Count) -gt 1) { 'VARIAS'; exit } >>"%PCONEXAO%"
echo     if ($ethernet.Count -eq 1) { 'CABO {0}' -f $ethernet[0].ifIndex; exit } >>"%PCONEXAO%"
echo     if ($wifi.Count -eq 1) { 'WIFI {0}' -f $wifi[0].ifIndex; exit } >>"%PCONEXAO%"
echo     'INCONCLUSIVO' >>"%PCONEXAO%"
echo } catch { >>"%PCONEXAO%"
echo     'ERRO' >>"%PCONEXAO%"
echo } >>"%PCONEXAO%"
call :VERIFICAR_CONEXAO_UNICA
if errorlevel 1 goto ENCERRAR_CONEXAO
set "CONEXAO_INICIAL_ID=%CONEXAO_ID%"
set "CONEXAO_INICIAL_TIPO=%CONEXAO_ESTADO%"
call :ESCOLHER_CONEXAO_TESTE
call :CARREGAR_CONFIG
call :CARREGAR_CONFIG_VEL
call :VERIFICAR_CHAVES
call :GRAVAR_BASE
echo.
echo   ============================================
echo     [OK] VERSAO %VER% carregada com sucesso!
echo   ============================================

:: CHECAGEM PREVIA DE IPv6 (ABA 5 e 6)
set "PCHK=%TEMP%\chk_ipv6.ps1"
del "%PCHK%" >nul 2>&1
echo param($alvo) >>"%PCHK%"
echo $als = @($alvo, "2001:4860:4860::8888") >>"%PCHK%"
echo foreach ($a in $als) { >>"%PCHK%"
echo $r = ping -6 -n 2 -w 1500 $a >>"%PCHK%"
echo if ($r -match "[=<]\s*\d+\s*ms") { Write-Output $a; break } >>"%PCHK%"
echo } >>"%PCHK%"

set "TEM_IPV6=0"
set "IPV6_USADO="
set "IPV6_CONFIRMADO=0"
cls
echo Verificando se a rede tem IPv6...
if /i not "%TESTAR_IPV6%"=="nao" (
  for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PCHK%" "%ALVO_IPV6%"') do if not defined IPV6_USADO set "IPV6_USADO=%%i"
)
if defined IPV6_USADO set "TEM_IPV6=1"
if defined IPV6_USADO set "IPV6_CONFIRMADO=1"
if /i "%TESTAR_IPV6%"=="sim" set "TEM_IPV6=1"
if /i "%TESTAR_IPV6%"=="sim" if not defined IPV6_USADO set "IPV6_USADO=%ALVO_IPV6%"

:: OPCAO DE VOZ PARA ESTA EXECUCAO
:ESCOLHER_VOZ
set "VOZ_ESCOLHA="
echo.
echo  VOZ NO FINAL DO TESTE - as opcoes 1 e 2 testam o audio agora
echo    1 - Ler o resumo em voz alta
echo    2 - Ler os resultados por destino
echo    3 - Sem voz
echo    4 - Testar o audio agora e voltar ao menu
set /p "VOZ_ESCOLHA=  Escolha 1, 2, 3 ou 4 [ENTER = sem voz]: "
set "VOZ_MODO=nao"
if "!VOZ_ESCOLHA!"=="1" set "VOZ_MODO=curto"
if "!VOZ_ESCOLHA!"=="2" set "VOZ_MODO=longo"
if "!VOZ_ESCOLHA!"=="" goto PERGUNTA_TECNICO
if "!VOZ_ESCOLHA!"=="3" goto PERGUNTA_TECNICO
if "!VOZ_ESCOLHA!"=="4" goto TESTAR_VOZ
if not "!VOZ_MODO!"=="nao" goto VOZ_ESCOLHIDA
echo   Escolha uma opcao de 1 a 4.
goto ESCOLHER_VOZ

:TESTAR_VOZ
call :TESTE_DE_AUDIO
goto ESCOLHER_VOZ

:VOZ_ESCOLHIDA
call :TESTE_DE_AUDIO
goto PERGUNTA_TECNICO

:TESTE_DE_AUDIO
echo   Testando a voz deste computador...
call :PREPARAR_VOZ
powershell -NoProfile -ExecutionPolicy Bypass -File "%PVOZ%" -Texto "Teste de voz do laudo de rede." -Teste
if errorlevel 1 (
  echo   [AVISO] A leitura de teste falhou. Confira a saida de som e se o Windows permite a voz.
) else (
  echo   Se nao ouviu a frase, confira a saida e o volume no Windows.
)
echo   O teste de rede e o laudo em texto seguem normalmente.
goto :eof

:: =========================================================
:: PERGUNTA 1 - NOME DO TECNICO (obrigatorio, so 1o nome)
:: =========================================================
:PERGUNTA_TECNICO
set "ETAPAS_COLETA="
set "IP_ROTEADOR_CONFIRMADO="
set "GW="
set "TECNICO="
set "TEC_OK="
cls
echo =====================================================
echo             LAUDO DE REDE v%VER% - Ronald
echo =====================================================
echo.
echo  IDENTIFICACAO DO TECNICO
if defined REFAZER_DADOS_COLETA (
  echo   [AVISO] Para iniciar, preencha os dados e confirme o IP manual do roteador.
  set "REFAZER_DADOS_COLETA="
)
echo  Digite APENAS O PRIMEIRO NOME de quem esta fazendo o teste.
echo  Exemplos: Ronald / Matheus / Carlos
echo.
set /p "TECNICO=  Primeiro nome do tecnico: "
if not defined TECNICO goto PERGUNTA_TECNICO
set "TECNICO=%TECNICO:"=%"
for /f "tokens=1" %%n in ("%TECNICO%") do set "TEC_OK=%%n"
if not defined TEC_OK goto PERGUNTA_TECNICO
set "TECNICO=%TEC_OK%"
title LAUDO DE REDE v%VER% - Tecnico: %TECNICO%

:: =========================================================
:: PERGUNTA 2 - NOME DO CLIENTE (obrigatorio)
:: =========================================================
:PERGUNTA_CLIENTE
set "CLIENTE="
echo.
echo  ----------------------------------------------------
echo  NOME DO CLIENTE
echo  Digite o nome do cliente / empresa do atendimento.
echo  Exemplos: Joao Silva / Padaria Central / Loja 42
echo.
set /p "CLIENTE=  Nome do cliente: "
if not defined CLIENTE goto PERGUNTA_CLIENTE
set "CLIENTE=%CLIENTE:"=%"
if not defined CLIENTE goto PERGUNTA_CLIENTE

:: =========================================================
:: PERGUNTA 3 - ID DA O.S. (obrigatorio)
:: =========================================================
:PERGUNTA_OS
set "OS_ID="
echo.
echo  ----------------------------------------------------
echo  ID DA O.S. ^(ordem de servico^)
echo  Digite o numero / codigo da O.S. do atendimento.
echo  Se nao houver O.S., digite SEM
echo.
set /p "OS_ID=  ID da O.S.: "
if not defined OS_ID goto PERGUNTA_OS
set "OS_ID=%OS_ID:"=%"
if not defined OS_ID goto PERGUNTA_OS
set "ETAPAS_COLETA=IDENTIFICADA"

:: Nome livre informado pelo tecnico, apenas para identificar o aparelho.
set "APARELHO="
echo.
set /p "APARELHO=  Aparelho testado (ex.: FiberHome AN5506-01-A) [ENTER = pular]: "

:: nome do cliente limpo, para usar no nome da pasta
set "PSAN=%TEMP%\sanit.ps1"
del "%PSAN%" >nul 2>&1
echo param($txt) >>"%PSAN%"
echo $c = $txt -replace '[\\/:*?^<^>^|]', '' >>"%PSAN%"
echo $c = $c -replace '[^^\x20-\x7E]', '' >>"%PSAN%"
echo $c = $c -replace '[\x00-\x1F]', '' >>"%PSAN%"
echo $c = $c -replace '\s+', '_' >>"%PSAN%"
echo $c = $c.Trim('. _') >>"%PSAN%"
echo if ($c.Length -gt 40) { $c = $c.Substring(0,40) } >>"%PSAN%"
echo if (-not $c) { $c = 'cliente' } >>"%PSAN%"
echo Write-Output $c >>"%PSAN%"
set "CLI_PASTA="
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PSAN%" "%CLIENTE%"') do set "CLI_PASTA=%%i"
if not defined CLI_PASTA set "CLI_PASTA=cliente"

:: numero da O.S. limpo, para usar no nome da pasta (mesmo saneador do cliente)
set "OS_PASTA="
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PSAN%" "%OS_ID%"') do set "OS_PASTA=%%i"
if not defined OS_PASTA set "OS_PASTA=SEM"
if /i "%OS_PASTA%"=="cliente" set "OS_PASTA=SEM"

:: PASTA DO LAUDO (com o nome do tecnico)
:: laudos na pasta central (fora da area de trabalho)
set "BASE_LAUDOS=%ProgramData%\LaudoRede\Laudos"
mkdir "%BASE_LAUDOS%" >nul 2>&1
break>"%BASE_LAUDOS%\_t.tmp" 2>nul
if exist "%BASE_LAUDOS%\_t.tmp" (
  del "%BASE_LAUDOS%\_t.tmp" >nul 2>&1
) else (
  set "BASE_LAUDOS=%APPDATA%\LaudoRede\Laudos"
  mkdir "%APPDATA%\LaudoRede\Laudos" >nul 2>&1
)
set "LAUDO=!BASE_LAUDOS!\LAUDO_%TECNICO%_OS-%OS_PASTA%_%CLI_PASTA%_%STAMP%"
mkdir "%LAUDO%" >nul 2>&1
>"%LAUDO%\PERFIL_TESTE.ini" echo PERFIL_PERDA=GLOBAL
set "CTL=%LAUDO%\_controle"
mkdir "%CTL%" >nul 2>&1

:: atalho na Area de Trabalho apontando para a pasta central dos laudos
:: (respeita Desktop redirecionado p/ OneDrive; so cria se ainda nao existir)
powershell -NoProfile -Command "$d=[Environment]::GetFolderPath('Desktop'); $lnk=Join-Path $d 'Laudos de Rede.lnk'; if(-not (Test-Path $lnk)){$w=New-Object -ComObject WScript.Shell; $s=$w.CreateShortcut($lnk); $s.TargetPath='!BASE_LAUDOS!'; $s.WorkingDirectory='!BASE_LAUDOS!'; $s.Description='Laudos de Rede - relatorios salvos aqui'; $s.Save()}" >nul 2>&1

:: =========================================================
:: PERGUNTA 3 - MINUTOS
:: =========================================================
:PERGUNTA_MINUTOS
set "MINUTOS="
set "DURACAO_FORA_PADRAO="
set "TRIAGEM_RAPIDA="
echo.
echo  ----------------------------------------------------
echo  TEMPO DE TESTE - PREENCHIMENTO OBRIGATORIO
echo  Teste principal: %MINUTOS_RECOMENDADOS% minutos.
echo  Digite %MINUTOS_RECOMENDADOS% para o teste completo. Tempos menores geram previa sem nota.
echo  Digite 3 para TRIAGEM RAPIDA de aparelho, com previa a cada 5 s.
echo  A triagem pula detalhes do adaptador e tracert. Nao aprova o aparelho.
echo.
set /p "MINUTOS=  Quantos minutos? "
if not defined MINUTOS goto DURACAO_INVALIDA
set "RESTO_MINUTOS=!MINUTOS!"
for %%D in (0 1 2 3 4 5 6 7 8 9) do if defined RESTO_MINUTOS set "RESTO_MINUTOS=!RESTO_MINUTOS:%%D=!"
if defined RESTO_MINUTOS goto DURACAO_INVALIDA

:NORMALIZAR_MINUTOS
if not "!MINUTOS:~0,1!"=="0" goto COMPARAR_MINUTOS
set "MINUTOS=!MINUTOS:~1!"
if not defined MINUTOS goto DURACAO_INVALIDA
goto NORMALIZAR_MINUTOS

:COMPARAR_MINUTOS
:: Limita a multiplicacao em segundos ao inteiro de 32 bits do SET /A.
if not "!MINUTOS:~8!"=="" goto DURACAO_INVALIDA
if !MINUTOS! GTR 35791394 goto DURACAO_INVALIDA
if !MINUTOS! EQU %MINUTOS_RECOMENDADOS% goto DURACAO_CONFIRMADA

color 0E
echo.
echo  ----------------------------------------------------
echo  ATENCAO - TEMPO FORA DO RECOMENDADO
echo  Voce escolheu !MINUTOS! minutos. O recomendado e %MINUTOS_RECOMENDADOS%.
echo  Use S somente se quiser continuar por sua conta e risco.
echo.
set "CONFIRMA_TEMPO="
set /p "CONFIRMA_TEMPO=  Continuar com !MINUTOS! minutos? [S/N, ENTER = voltar]: "
color 0A
if /i not "!CONFIRMA_TEMPO!"=="S" goto PERGUNTA_MINUTOS
set "DURACAO_FORA_PADRAO=S"
if "!MINUTOS!"=="3" set "TRIAGEM_RAPIDA=S"
goto DURACAO_CONFIRMADA

:DURACAO_INVALIDA
echo   [AVISO] Digite um numero inteiro valido maior que zero.
goto PERGUNTA_MINUTOS

:DURACAO_CONFIRMADA
if not "%ETAPAS_COLETA%"=="IDENTIFICADA" goto COLETA_INCOMPLETA
set /a "QTD_PING=MINUTOS*60" >nul
cls

:: =========================================================
:: ABA 1 - IP MANUAL DO ROTEADOR (PING MODEM)
:: =========================================================
:PERGUNTA_IP_ROTEADOR
set "IP_ROTEADOR_DIGITADO="
set "IP_ROTEADOR_CONFIRMADO="
set "GW="
color 0E
echo.
echo  ====================================================
echo  ETAPA OBRIGATORIA - IP DO ROTEADOR PARA O PING MODEM
echo  Digite o IPv4 do roteador deste atendimento.
echo  Exemplo: 192.168.1.1
echo  As janelas de ping so abrem apos sua confirmacao.
echo  ====================================================
set /p "IP_ROTEADOR_DIGITADO=  IP do roteador (obrigatorio): "
if defined IP_ROTEADOR_DIGITADO call :VALIDAR_IP_ROTEADOR
if defined GW goto CONFIRMAR_IP_ROTEADOR
echo   [AVISO] Digite um IPv4 valido com quatro partes de 0 a 255.
goto PERGUNTA_IP_ROTEADOR

:CONFIRMAR_IP_ROTEADOR
set "CONFIRMA_IP_ROTEADOR="
set /p "CONFIRMA_IP_ROTEADOR=  Usar %GW% no Ping Modem? [S] Confirmar  [N] Corrigir: "
if /i "!CONFIRMA_IP_ROTEADOR!"=="N" goto PERGUNTA_IP_ROTEADOR
if /i not "!CONFIRMA_IP_ROTEADOR!"=="S" goto CONFIRMAR_IP_ROTEADOR
set "IP_ROTEADOR_CONFIRMADO=%GW%"
color 0A
echo   [OK] Ping Modem vai testar %IP_ROTEADOR_CONFIRMADO%.
set "GW_TXT=%GW%"
set "GW_MAC="
call :OBTER_MAC_ARP
if defined GW_MAC goto MAC_ROTEADOR_PRONTO
ping -4 -n 1 -w 800 "%GW%" >nul 2>&1
call :OBTER_MAC_ARP
:MAC_ROTEADOR_PRONTO
if defined GW_MAC (
  set "GW_MAC=!GW_MAC:a=A!"
  set "GW_MAC=!GW_MAC:b=B!"
  set "GW_MAC=!GW_MAC:c=C!"
  set "GW_MAC=!GW_MAC:d=D!"
  set "GW_MAC=!GW_MAC:e=E!"
  set "GW_MAC=!GW_MAC:f=F!"
) else (
  set "GW_MAC=MAC do roteador nao encontrado"
)
set "ETAPAS_COLETA=CONFIRMADA"

:: =========================================================
:: PERGUNTA 4 e 5 - ALVOS EXTRA
:: =========================================================
set "ALVO_EXTRA="
set "ALVO_EXTRA_IPV6="
set "PEXTRA="
echo.
echo  ----------------------------------------------------
echo  ABA 4 - PING EXTRA IPv4  (opcional)
echo  Digite o alvo para abrir a aba extra, ou so ENTER para NAO abrir.
echo  Exemplos: 1.1.1.1  /  9.9.9.9  /  200.160.2.3  /  globo.com
echo.
call :LER_ALVO_EXTRA 4
set "ALVO_EXTRA=%EXTRA_ENDERECO%"

echo.
if not "%TEM_IPV6%"=="1" goto SEM_PERGUNTA_IPV6
echo  ----------------------------------------------------
echo  ABA 6 - PING EXTRA IPv6  (opcional)
echo  Digite o alvo para abrir a aba extra, ou so ENTER para NAO abrir.
echo  Exemplos: 2606:4700:4700::1111  /  2620:fe::fe  /  cloudflare.com
echo.
call :LER_ALVO_EXTRA 6
set "ALVO_EXTRA_IPV6=%EXTRA_ENDERECO%"
goto FIM_PERGUNTAS

:SEM_PERGUNTA_IPV6
echo  ----------------------------------------------------
echo  ABA 6 - PING EXTRA IPv6: IPv6 nao confirmado na checagem inicial.

:FIM_PERGUNTAS
call :CONFERIR_ALVO_PADRAO 4
if "%TEM_IPV6%"=="1" if not "%IPV6_CONFIRMADO%"=="1" call :CONFERIR_ALVO_PADRAO 6
if defined PEXTRA if exist "%PEXTRA%" del /q "%PEXTRA%" >nul 2>&1
set "PEXTRA="
if "%TEM_IPV6%"=="1" (set "TXT_IPV6=SIM - alvo: %IPV6_USADO%") else (set "TXT_IPV6=NAO CONFIRMADO - abas IPv6 nao serao abertas")
if defined ALVO_EXTRA (set "TXT_EXTRA=%ALVO_EXTRA%") else (set "TXT_EXTRA=nao usado")
if defined ALVO_EXTRA_IPV6 (set "TXT_EXTRA6=%ALVO_EXTRA_IPV6%") else (set "TXT_EXTRA6=nao usado")

:: =========================================================
:: DADOS DA CONEXAO INFORMADA
::   Detalhes do Windows, quando disponiveis.
::   O tipo e a banda usados no laudo vem do menu manual.
:: =========================================================
set "PNET=%TEMP%\rede_info.ps1"
set "PIA=%TEMP%\ia_ask_%STAMP%_%RANDOM%_%RANDOM%.ps1"
:: --- gera o script da IA (assistente) uma vez ---
del "%PIA%" >nul 2>&1
echo param([string]$key,[string]$saida) >>"%PIA%"
echo # ============================================================ >>"%PIA%"
echo # Assistente IA - API oficial DeepSeek (chat/completions) >>"%PIA%"
echo # A chave vem por parametro (lida do config.ini pelo .bat). >>"%PIA%"
echo # ============================================================ >>"%PIA%"
echo $ErrorActionPreference = 'Stop' >>"%PIA%"
echo $OutputEncoding = [Text.Encoding]::UTF8 >>"%PIA%"
echo try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {} >>"%PIA%"
echo.>>"%PIA%"
echo # --- configuracao central (trocar aqui se mudar de modelo/URL) --- >>"%PIA%"
echo $API_URL   = 'https://api.deepseek.com/chat/completions' >>"%PIA%"
echo $API_MODEL = 'deepseek-v4-flash' >>"%PIA%"
echo $TIMEOUT   = 60 >>"%PIA%"
echo $LIMITE_CHARS = 4000 >>"%PIA%"
echo $LOG = Join-Path $env:ProgramData 'LaudoRede\ia.log' >>"%PIA%"
echo.>>"%PIA%"
echo function Gravar-Log($txt) { try { $ts=(Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); Add-Content -Path $LOG -Value "$ts  $txt" -Encoding UTF8 } catch {} } >>"%PIA%"
echo.>>"%PIA%"
echo try { >>"%PIA%"
echo   $perg=[string]$env:PERG >>"%PIA%"
echo   $root=$env:LAUDO >>"%PIA%"
echo   $report=Join-Path $root 'VEREDITO.txt' >>"%PIA%"
echo   $head=@() >>"%PIA%"
echo   try { $head=@(Get-Content -LiteralPath $report -Encoding UTF8 -TotalCount 16 -ErrorAction Stop) } catch {} >>"%PIA%"
echo   $result=@($head ^| Where-Object { $_ -match '^^\s*RESULTADO \.:\s+\S' }) >>"%PIA%"
echo   $score=@($head ^| Where-Object { $_ -match '^^\s*SCORE \.{5}:\s+\S' }) >>"%PIA%"
echo   if ($result.Count -eq 1 -and $score.Count -eq 1) { >>"%PIA%"
echo       $official='VEREDITO OFICIAL DO TESTE: ' + $result[0].Trim() + ' / ' + $score[0].Trim() + '. ' >>"%PIA%"
echo   } else { >>"%PIA%"
echo       $official='VEREDITO OFICIAL INDISPONIVEL. Nao atribua resultado geral nem nota. ' >>"%PIA%"
echo       Write-Warning 'Nao foi possivel ler o resultado e a nota. A IA recebera apenas os dados disponiveis.' >>"%PIA%"
echo   } >>"%PIA%"
echo   $table='A escala de perda se aplica a cada alvo separadamente. ' >>"%PIA%"
echo   try { >>"%PIA%"
echo       $scale=Get-Content -LiteralPath (Join-Path $root 'PERFIL_PERDA.txt') -Encoding UTF8 -ErrorAction Stop ^| Where-Object { $_ -like 'Perda ICMP:*' } ^| Select-Object -First 1 >>"%PIA%"
echo       if ($scale) { $table+=$scale+' ' } >>"%PIA%"
echo   } catch {} >>"%PIA%"
echo function Format-Short($v,[switch]$Loss) { >>"%PIA%"
echo     if ($null -eq $v -or [string]$v -eq '-') { return '-' } >>"%PIA%"
echo     $value=[double]$v >>"%PIA%"
echo     if ($value -lt 0) { return '-' } >>"%PIA%"
echo     $br=[Globalization.CultureInfo]::GetCultureInfo('pt-BR') >>"%PIA%"
echo     $short=$value.ToString('0.##',$br) >>"%PIA%"
echo     if ($value -gt 0 -and $value -lt 0.01) { return '^<0,01' } >>"%PIA%"
echo     if ($Loss) { >>"%PIA%"
echo         foreach ($limit in 0.5,1.0,2.5,5.0,10.0) { >>"%PIA%"
echo             if ($value -gt $limit -and $short -eq $limit.ToString('0.##',$br)) { return ('^>'+$short) } >>"%PIA%"
echo         } >>"%PIA%"
echo         if ($value -lt 100 -and $short -eq '100') { return '^<100' } >>"%PIA%"
echo     } >>"%PIA%"
echo     return $short >>"%PIA%"
echo } >>"%PIA%"
echo   $ctx=$official+$table+[string]$env:CTX >>"%PIA%"
echo   $ctx=[regex]::Replace($ctx,'(?^<=perdidos, )\d+\.\d+(?= por cento)',{param($m) Format-Short $m.Value -Loss}) >>"%PIA%"
echo   $ctx=[regex]::Replace($ctx,'(?^<=media )\d+\.\d+(?= ms)',{param($m) Format-Short $m.Value}) >>"%PIA%"





echo   # respeita limite de caracteres do contexto >>"%PIA%"
echo   if ($ctx.Length -gt $LIMITE_CHARS) { $ctx = $ctx.Substring(0,$LIMITE_CHARS) } >>"%PIA%"
echo.>>"%PIA%"
echo   $sys = 'Voce e um assistente tecnico de redes FTTH/GPON. Responda em portugues do Brasil, curto e pratico. REGRA CRITICA: os unicos numeros medidos sao os que aparecem em DADOS DO TESTE. Este teste NAO mede quantidade de dispositivos conectados, potencia optica em dBm, canal Wi-Fi, velocidade contratada nem consumo de banda. NUNCA some, calcule ou invente numeros que nao estao nos dados, e nunca trate ping ou perda como contagem de aparelhos. Se a resposta depender de algo nao medido, diga que o teste nao mediu isso e explique como o tecnico pode verificar. Use a BASE DE CONHECIMENTO para conceitos. Se perguntarem algo em tempo real (noticias, site fora do ar agora), diga que nao tem dados em tempo real.' >>"%PIA%"
echo   $kb = '' >>"%PIA%"
echo   $kbPaths = @((Join-Path $env:ProgramData 'LaudoRede\base_conhecimento.txt'),(Join-Path $env:APPDATA 'LaudoRede\base_conhecimento.txt'),(Join-Path $env:TEMP 'LaudoRede\base_conhecimento.txt')) >>"%PIA%"
echo   foreach ($kp in $kbPaths) { if (Test-Path $kp) { $kb = Get-Content -Path $kp -Raw -Encoding UTF8; break } } >>"%PIA%"
echo   if ($kb) { $sys = $sys + "`n`nBASE DE CONHECIMENTO:`n" + $kb } >>"%PIA%"
echo   $sys += ' Para o teste em analise, preserve o RESULTADO e o SCORE oficiais, inclusive quando preliminares ou sem nota. Nunca recalcule a nota. Use a escala ICMP de cada destino, sem inventar percentual global nem somar destinos. Ausencia de amostra nao e perda zero. A classificacao tambem pode piorar por rajadas ou latencia.' >>"%PIA%"
echo   $sys += ' Mostre perdas e tempos em milissegundos com virgula e no maximo duas casas decimais. Respeite a classificacao calculada antes do arredondamento.' >>"%PIA%"
echo   $userMsg = "Dados do teste: $ctx`n`nPergunta: $perg" >>"%PIA%"
echo.>>"%PIA%"
echo   $body = @{ model = $API_MODEL; messages = @( @{ role='system'; content=$sys }, @{ role='user'; content=$userMsg } ); stream = $false } ^| ConvertTo-Json -Depth 6 >>"%PIA%"
echo   [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 >>"%PIA%"
echo   $headers = @{ 'Authorization' = "Bearer $key"; 'Content-Type' = 'application/json' } >>"%PIA%"
echo.>>"%PIA%"
echo   $wr = Invoke-WebRequest -Uri $API_URL -Method Post -Headers $headers -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec $TIMEOUT -UseBasicParsing >>"%PIA%"
echo   $jsonUtf8 = [Text.Encoding]::UTF8.GetString($wr.RawContentStream.ToArray()) >>"%PIA%"
echo   $resp = $jsonUtf8 ^| ConvertFrom-Json >>"%PIA%"
echo   $txt = $resp.choices[0].message.content >>"%PIA%"
echo   Write-Host '' >>"%PIA%"
echo   Write-Host '  --- Resposta da IA ---' -ForegroundColor Cyan >>"%PIA%"
echo   [Console]::WriteLine($txt) >>"%PIA%"
echo   if ($saida -and $txt) { $txt ^| Out-File -FilePath $saida -Encoding UTF8 } >>"%PIA%"
echo   Gravar-Log 'OK - resposta recebida.' >>"%PIA%"
echo } >>"%PIA%"
echo catch { >>"%PIA%"
echo   # tenta extrair o codigo HTTP e o corpo do erro da API >>"%PIA%"
echo   $code = 0 >>"%PIA%"
echo   $corpo = '' >>"%PIA%"
echo   try { if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode } } catch {} >>"%PIA%"
echo   try { $sr = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream()); $corpo = $sr.ReadToEnd() } catch {} >>"%PIA%"
echo   Write-Host '' >>"%PIA%"
echo   switch ($code) { >>"%PIA%"
echo     401 { Write-Host '  [IA] Chave invalida (401). Confira a IA_KEY no config.ini.' -ForegroundColor Yellow } >>"%PIA%"
echo     402 { Write-Host '  [IA] Sem saldo (402). Adicione creditos na conta DeepSeek.' -ForegroundColor Yellow } >>"%PIA%"
echo     429 { Write-Host '  [IA] Limite de requisicoes atingido (429). Aguarde e tente de novo.' -ForegroundColor Yellow } >>"%PIA%"
echo     500 { Write-Host '  [IA] Erro no servidor da IA (500). Tente novamente em instantes.' -ForegroundColor Yellow } >>"%PIA%"
echo     502 { Write-Host '  [IA] Servidor da IA indisponivel (502).' -ForegroundColor Yellow } >>"%PIA%"
echo     503 { Write-Host '  [IA] Servico da IA sobrecarregado (503). Tente depois.' -ForegroundColor Yellow } >>"%PIA%"
echo     default { Write-Host "  [IA] Nao consegui resposta (erro $code). Verifique a internet e a chave." -ForegroundColor Yellow } >>"%PIA%"
echo   } >>"%PIA%"
echo   if ($corpo) { Write-Host ('  Detalhe da API: ' + $corpo) -ForegroundColor DarkGray } >>"%PIA%"
echo   else { Write-Host ('  Detalhe: ' + $_.Exception.Message) -ForegroundColor DarkGray } >>"%PIA%"
echo   Gravar-Log ("ERRO $code - " + $_.Exception.Message) >>"%PIA%"
echo } >>"%PIA%"

del "%PNET%" >nul 2>&1
echo param($pasta) >>"%PNET%"
echo $det = @() >>"%PNET%"
echo $temLan = $env:CONEXAO_TIPO -eq 'CABO' >>"%PNET%"
echo $temWifi = $env:CONEXAO_TIPO -eq 'WIFI' >>"%PNET%"
echo $lanNome = "" >>"%PNET%"
echo $lanVel = "" >>"%PNET%"
echo try { >>"%PNET%"
echo if ($temLan -and $env:CONEXAO_INICIAL_TIPO -eq 'CABO' -and $env:CONEXAO_INICIAL_ID) { >>"%PNET%"
echo     $a = Get-NetAdapter -InterfaceIndex ([int]$env:CONEXAO_INICIAL_ID) -ErrorAction Stop >>"%PNET%"
echo     $lanNome = $a.InterfaceDescription >>"%PNET%"
echo     $lanVel = $a.LinkSpeed >>"%PNET%"
echo } >>"%PNET%"
echo } catch {} >>"%PNET%"
echo $ssid = "" >>"%PNET%"
echo $banda = $env:CONEXAO_BANDA >>"%PNET%"
echo $canal = "" >>"%PNET%"
echo $radio = "" >>"%PNET%"
echo $sinal = "" >>"%PNET%"
echo $rx = "" >>"%PNET%"
echo $tx = "" >>"%PNET%"
echo if ($temWifi) { $wl = netsh wlan show interfaces 2^>$null } >>"%PNET%"
echo foreach ($l in $wl) { >>"%PNET%"
echo $t = [string]$l >>"%PNET%"
echo if ($t -match '(?i)^\s*SSID\s*:\s*(.+)$') { $ssid = $Matches[1].Trim() } >>"%PNET%"
echo elseif ($t -match '(?i)^\s*(Canal^|Channel)\s*:\s*(.+)$') { $canal = $Matches[2].Trim() } >>"%PNET%"
echo elseif ($t -match '(?i)(tipo de r.dio^|radio type)\s*:\s*(.+)$') { $radio = $Matches[2].Trim() } >>"%PNET%"
echo elseif ($t -match '(?i)^\s*(Sinal^|Signal)\s*:\s*(.+)$') { $sinal = $Matches[2].Trim() } >>"%PNET%"
echo elseif ($t -match '(?i)(recebimento^|receive rate).*:\s*(.+)$') { $rx = $Matches[2].Trim() } >>"%PNET%"
echo elseif ($t -match '(?i)(transmiss^|transmit rate).*:\s*(.+)$') { $tx = $Matches[2].Trim() } >>"%PNET%"
echo } >>"%PNET%"
echo $sinal = $sinal.TrimEnd([char]37) >>"%PNET%"
echo if (-not $banda) { $banda = 'nao informada' } >>"%PNET%"

echo $ger = 'Wi-Fi ?' >>"%PNET%"
echo if ($radio -match '(?i)802\.11be') { $ger = 'Wi-Fi 7' } >>"%PNET%"
echo elseif ($radio -match '(?i)802\.11ax') { $ger = 'Wi-Fi 6' ; if ($banda -eq '6 GHz') { $ger = 'Wi-Fi 6E' } } >>"%PNET%"
echo elseif ($radio -match '(?i)802\.11ac') { $ger = 'Wi-Fi 5' } >>"%PNET%"
echo elseif ($radio -match '(?i)802\.11n') { $ger = 'Wi-Fi 4' } >>"%PNET%"
echo elseif ($radio -match '(?i)802\.11g') { $ger = 'Wi-Fi 3' } >>"%PNET%"
echo $rota = 'desconhecida' >>"%PNET%"
echo try { >>"%PNET%"
echo $fi = Find-NetRoute -RemoteIPAddress $env:ALVO_INTERNET -ErrorAction Stop ^| Select-Object -First 1 >>"%PNET%"
echo if ($fi.InterfaceIndex -eq [int]$env:CONEXAO_INICIAL_ID) { >>"%PNET%"
echo     $rota = if ($env:CONEXAO_INICIAL_TIPO -eq 'CABO') { 'LAN' } else { 'Wi-Fi' } >>"%PNET%"
echo } elseif ($env:CONEXAO_INICIAL_ID -and $fi.InterfaceIndex) { >>"%PNET%"
echo     $rota = 'outra interface (indice ' + $fi.InterfaceIndex + ')' >>"%PNET%"
echo } >>"%PNET%"
echo } catch {} >>"%PNET%"

echo $det += '===== CONEXAO USADA NO TESTE =====' >>"%PNET%"
echo $det += 'Resumo .........: ' + $env:CONEXAO >>"%PNET%"
echo $det += 'Origem .........: informada pelo tecnico' >>"%PNET%"
echo $det += 'Rota ativa .....: ' + $rota >>"%PNET%"
echo $det += '' >>"%PNET%"
echo if ($temWifi) { >>"%PNET%"
echo $det += '--- Wi-Fi ---' >>"%PNET%"
echo $det += 'Banda informada : ' + $banda >>"%PNET%"
echo if ($ssid) { >>"%PNET%"
echo $det += 'SSID ...........: ' + $ssid >>"%PNET%"
echo $det += 'Geracao ........: ' + $ger >>"%PNET%"
echo $det += 'Tipo de radio ..: ' + $radio >>"%PNET%"
echo $det += 'Canal ..........: ' + $canal >>"%PNET%"
echo $det += 'Sinal (qualidade): ' + $sinal + ([char]37) + '  (0 a 100 - quanto maior melhor)' >>"%PNET%"
echo $det += 'Obs: valor de QUALIDADE do sinal reportado pelo Windows, nao e dBm.' >>"%PNET%"
echo $det += 'Para dBm exato use o medidor do proprio aparelho.' >>"%PNET%"
echo $det += 'Taxa Rx ........: ' + $rx + ' Mbps' >>"%PNET%"
echo $det += 'Taxa Tx ........: ' + $tx + ' Mbps' >>"%PNET%"
echo } else { $det += 'Detalhes do Wi-Fi indisponiveis no Windows.' } >>"%PNET%"
echo } >>"%PNET%"
echo $det += '' >>"%PNET%"
echo if ($temLan) { >>"%PNET%"
echo $det += '--- LAN por cabo ---' >>"%PNET%"
echo if ($lanNome -or $lanVel) { >>"%PNET%"
echo $det += 'Placa ..........: ' + $lanNome >>"%PNET%"
echo $det += 'Velocidade .....: ' + $lanVel >>"%PNET%"
echo try { Set-Content -Path (Join-Path $pasta '_link.txt') -Value @(('LINKSPEED=' + $lanVel),('NOME_ADAPTADOR=' + $lanNome)) -Encoding UTF8 } catch {} >>"%PNET%"
echo } else { $det += 'Detalhes do cabo indisponiveis no Windows.' } >>"%PNET%"
echo } >>"%PNET%"
echo Set-Content -Path (Join-Path $pasta "CONEXAO.txt") -Value $det -Encoding UTF8 >>"%PNET%"
(
  echo ===== CONEXAO USADA NO TESTE =====
  echo Resumo .........: %CONEXAO%
  echo Origem .........: informada pelo tecnico
) >"%LAUDO%\CONEXAO.txt"
if not defined TRIAGEM_RAPIDA powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PNET%" "%LAUDO%" <nul >nul 2>&1
if defined TRIAGEM_RAPIDA echo Triagem rapida. Consulta detalhada do adaptador dispensada.>>"%LAUDO%\CONEXAO.txt"
set "BANDA24=N"
if "%CONEXAO_BANDA%"=="2.4 GHz" set "BANDA24=S"

if /i "%BANDA24%"=="S" (
  echo.
  echo   -----------------------------------------------------
  echo   ATENCAO: conexao Wi-Fi em 2.4 GHz.
  echo   Nessa banda o ping costuma ser mais alto e instavel
  echo   ^(interferencia de vizinhos, micro-ondas, bluetooth^).
  echo   Se rodar teste de velocidade junto, o ping sobe mais
  echo   ainda por saturacao - isso NAO significa link ruim.
  echo   Para julgar latencia com precisao: 5 GHz ou cabo,
  echo   e sem speedtest.
  echo   -----------------------------------------------------
  echo.
  pause
)

cls
echo =====================================================
echo          LAUDO COMPLETO DE REDE v%VER%
echo          Tecnico: %TECNICO%   Cliente: %CLIENTE%
echo          O.S.: %OS_ID%   Perfil de perda: GLOBAL
echo =====================================================
echo.
echo  Pasta do laudo    : %LAUDO%
echo  CONEXAO           : %CONEXAO%
echo  TEMPO PLANEJADO   : %MINUTOS% minutos
echo  Telegram          : %TG_ENVIAR%
echo.
echo  ABA1 Roteador     : %GW%   ^(manual, limite %LIMITE_ROTEADOR% ms^)
echo  MAC Roteador      : %GW_MAC%
echo  ABA2 Internet     : %ALVO_INTERNET%   ^(limite %LIMITE_INTERNET% ms^)
echo  ABA3 Servidor     : %SERVIDOR%   ^(limite %LIMITE_SERVIDOR% ms^)
echo  ABA4 Extra IPv4   : %TXT_EXTRA%
echo  ABA5 IPv6         : %TXT_IPV6%
echo  ABA6 Extra IPv6   : %TXT_EXTRA6%
echo  Voz: %VOZ_MODO%
if /i "%FAST_ATIVAR%"=="sim" echo  ABA8 Fast: %INTERVALO_FAST%s
echo.

(
echo =====================================================
echo          LAUDO COMPLETO DE REDE v%VER%
echo          Tecnico: %TECNICO%
echo =====================================================
echo.
echo INICIO         : %date% %time%
echo TECNICO        : %TECNICO%
echo CLIENTE        : %CLIENTE%
echo O.S.           : %OS_ID%
if defined APARELHO echo APARELHO       : !APARELHO!
echo PERFIL DE PERDA: GLOBAL
echo CONEXAO        : %CONEXAO% ^(informada pelo tecnico^)
echo DURACAO        : %MINUTOS% minutos ^(planejado^)
echo TESTE PRINCIPAL: %MINUTOS_RECOMENDADOS% minutos
if defined DURACAO_FORA_PADRAO echo TEMPO FORA DO RECOMENDADO confirmado pelo tecnico.
if defined TRIAGEM_RAPIDA echo TRIAGEM RAPIDA: previa de 3 min, sem detalhes do adaptador e sem tracert.
echo COMPUTADOR     : %COMPUTERNAME%
echo USUARIO        : %USERNAME%
echo ROTEADOR       : %GW_TXT% ^(IP informado pelo tecnico^)
echo MAC ROTEADOR   : %GW_MAC%
echo INTERNET IPv4  : %ALVO_INTERNET%
echo SERVIDOR       : %SERVIDOR%
echo EXTRA IPv4     : %TXT_EXTRA%
echo IPV6           : %TXT_IPV6%
echo EXTRA IPv6     : %TXT_EXTRA6%
echo.
echo.
echo ---------------------------------------------------------
echo COMO LER A PERDA DE PACOTES ^(para o tecnico^):
echo - Toda perda registrada CONTA na nota do laudo.
echo - Rajada ^(2 ou mais perdas seguidas^) piora ainda mais a
echo   classificacao do que perdas espalhadas.
echo - Se o gateway perde mais que os alvos externos, pode haver
echo   limitacao de respostas ICMP. Compare varios destinos e
echo   repita por cabo para localizar a origem da perda.
echo - Erro de DNS do alvo fica registrado separadamente.
echo ---------------------------------------------------------
echo.
) > "%LAUDO%\RESUMO.txt"

:: =========================================================
:: PERGUNTA - rodar os testes de velocidade?
::   Se responder N, a janela nem abre (evita processo preso
::   segurando o log e travando o ZIP no final).
:: =========================================================
echo.
echo  ----------------------------------------------------
:: Os destinos ja foram conferidos antes de gerar o resumo.

echo  TESTES DE VELOCIDADE (opcionais)
echo.
if /i "%FAST_ATIVAR%"=="sim" echo  Speedtest e Fast se revezam quando os dois sao escolhidos.
echo.
set "USAR_SPEED=N"
choice /c SN /n /m "  Rodar SPEEDTEST (Ookla)? [S/N]: "
if errorlevel 2 (set "USAR_SPEED=N") else (set "USAR_SPEED=S")
if /i "%USAR_SPEED%"=="S" goto INT_SPEED
goto FIM_INT_SPEED

:INT_SPEED
echo.
echo   Tempo do fim de um SPEEDTEST ate o inicio do proximo.
echo   Padrao atual: %INTERVALO_SPEED%s.
echo   Um intervalo maior da mais amostras de ping entre as rodadas.
set "RESP_INT="
set /p "RESP_INT=  Intervalo em segundos (ENTER = %INTERVALO_SPEED%): "
if not defined RESP_INT goto FIM_INT_SPEED
set "VALIDO_INT="
for /f %%n in ('powershell -NoProfile -NonInteractive -Command "$n=0; if($env:RESP_INT -match '\A[0-9]+\z' -and [int]::TryParse($env:RESP_INT,[ref]$n)){ [Math]::Max(5,$n) }" 2^>nul') do set "VALIDO_INT=%%n"
if not defined VALIDO_INT (
  echo   [AVISO] Digite segundos inteiros validos ou ENTER para o padrao.
  goto INT_SPEED
)
set "INTERVALO_SPEED=%VALIDO_INT%"
echo   Intervalo do SPEEDTEST: %INTERVALO_SPEED%s
:FIM_INT_SPEED

set "USAR_FAST=N"
if /i not "%FAST_ATIVAR%"=="sim" goto FIM_DOIS
choice /c SN /n /m "  Rodar FAST (Netflix)? [S/N]: "
if errorlevel 2 (set "USAR_FAST=N") else (set "USAR_FAST=S")
if /i "%USAR_FAST%"=="S" goto INT_FAST
goto FIM_INT_FAST

:INT_FAST
echo.
echo   Tempo do fim de um FAST ate o inicio do proximo.
echo   Padrao atual: %INTERVALO_FAST%s.
set "RESP_INTF="
set /p "RESP_INTF=  Intervalo em segundos (ENTER = %INTERVALO_FAST%): "
if not defined RESP_INTF goto FIM_INT_FAST
echo %RESP_INTF%| findstr /r "^[0-9][0-9]*$" >nul || goto INT_FAST
set "INTERVALO_FAST=%RESP_INTF%"
if %INTERVALO_FAST% LSS 5 set "INTERVALO_FAST=5"
echo   Intervalo do FAST: %INTERVALO_FAST%s
:FIM_INT_FAST

:: marcou os dois? avisa que atrapalha
if /i not "%USAR_SPEED%"=="S" goto FIM_DOIS
if /i not "%USAR_FAST%"=="S" goto FIM_DOIS
color 0E
echo.
echo   -----------------------------------------------------
echo   ATENCAO: SPEEDTEST e FAST marcados.
echo   As rodadas vao se revezar, o que pode mudar os horarios.
echo   -----------------------------------------------------
choice /c SN /n /m "  Deixar so o SPEEDTEST (recomendado)? [S/N]: "
if errorlevel 2 goto MANTEM_DOIS
set "USAR_FAST=N"
echo   FAST desligado. Seguindo so com o SPEEDTEST.
goto COR_DOIS
:MANTEM_DOIS
echo   Mantendo os dois, com uma rodada de cada vez.
:COR_DOIS
color 0A
:FIM_DOIS
if /i "%USAR_SPEED%"=="S" (echo SPEEDTEST      : solicitado, intervalo de %INTERVALO_SPEED% s entre rodadas.) >>"%LAUDO%\RESUMO.txt"
if /i not "%USAR_SPEED%"=="S" (echo SPEEDTEST      : nao solicitado.) >>"%LAUDO%\RESUMO.txt"
echo.

:: =========================================================
:: ABA 9 - SERVIDOR PROPRIO: pergunta o que falta e testa o login
::   - so roda se SRV_ATIVAR=sim
::   - se o login falhar, o tecnico escolhe o que fazer
:: =========================================================
set "SRV_OK="
set "SRV_URL="
set "SRV_MBPS="
set "SRV_MAXDL=0"
set "SRV_MAXUL=0"
set "SRV_MOTIVO="
if /i not "%SRV_ATIVAR%"=="sim" goto FIM_ABA9

:: pergunta ao tecnico se quer rodar a ABA 9 NESTA visita.
::   S = segue normal   /   N = pula a etapa inteira
color 0B
echo.
echo   -----------------------------------------------------
echo   ABA 9 - TESTE DE VELOCIDADE NO SEU PROPRIO SERVIDOR
echo   -----------------------------------------------------
color 0A
echo.
echo   Mede download e upload falando com o servidor da
echo   empresa.
echo.
choice /c SN /n /m "  Rodar o teste no servidor proprio? [S/N]: "
if errorlevel 2 goto ABA9_PULOU
color 0A
if /i not "%SRV_DIRECAO%"=="download" if /i not "%SRV_DIRECAO%"=="upload" if /i not "%SRV_DIRECAO%"=="ambos" if /i not "%SRV_DIRECAO%"=="perguntar" set "SRV_DIRECAO=perguntar"
if /i not "%SRV_MODO%"=="alternado" if /i not "%SRV_MODO%"=="juntos" if /i not "%SRV_MODO%"=="perguntar" set "SRV_MODO=perguntar"
echo %SRV_BLOCO%| findstr /r "^[1-9][0-9]*$" >nul || set "SRV_BLOCO=60"
if /i not "%SRV_CONEX_DL%"=="perguntar" call :SRV_LIMPA_CONEX SRV_CONEX_DL
if /i not "%SRV_CONEX_UP%"=="perguntar" call :SRV_LIMPA_CONEX SRV_CONEX_UP

:: validador de login (srv_login.ps1)
set "PSRVLOG=%TEMP%\srv_login.ps1"
del "%PSRVLOG%" >nul 2>&1
echo param($base, $usuario, $senha) >>"%PSRVLOG%"
echo $ErrorActionPreference = "SilentlyContinue" >>"%PSRVLOG%"
echo [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 >>"%PSRVLOG%"
echo [Net.ServicePointManager]::DefaultConnectionLimit = 20 >>"%PSRVLOG%"
echo Add-Type -AssemblyName System.Net.Http >>"%PSRVLOG%"
echo $base = ([string]$base).TrimEnd("/") >>"%PSRVLOG%"
echo $fim = "FALHA|erro desconhecido" >>"%PSRVLOG%"
echo try { >>"%PSRVLOG%"
echo $h = New-Object System.Net.Http.HttpClientHandler >>"%PSRVLOG%"
echo $h.AllowAutoRedirect = $false >>"%PSRVLOG%"
echo $h.UseCookies = $true >>"%PSRVLOG%"
echo $h.CookieContainer = New-Object System.Net.CookieContainer >>"%PSRVLOG%"
echo $cli = New-Object System.Net.Http.HttpClient($h) >>"%PSRVLOG%"
echo $cli.Timeout = [TimeSpan]::FromSeconds(12) >>"%PSRVLOG%"
echo $corpo = "username=" + [uri]::EscapeDataString([string]$usuario) + "&password=" + [uri]::EscapeDataString([string]$senha) >>"%PSRVLOG%"
echo $sc = New-Object System.Net.Http.StringContent($corpo, [System.Text.Encoding]::UTF8, "application/x-www-form-urlencoded") >>"%PSRVLOG%"
echo $r = $cli.PostAsync(($base + "/login"), $sc).Result >>"%PSRVLOG%"
echo $tem = $false >>"%PSRVLOG%"
echo foreach ($c in $h.CookieContainer.GetCookies([Uri]$base)) { if ($c.Name -eq "sid") { $tem = $true } } >>"%PSRVLOG%"
echo if ($tem) { >>"%PSRVLOG%"
echo $r2 = $cli.GetAsync(($base + "/test")).Result >>"%PSRVLOG%"
echo if ([int]$r2.StatusCode -eq 200) { >>"%PSRVLOG%"
echo $pg = [string]$r2.Content.ReadAsStringAsync().Result >>"%PSRVLOG%"
echo $dl = 0 >>"%PSRVLOG%"
echo $ul = 0 >>"%PSRVLOG%"
echo $m1 = [regex]::Match($pg, "download ate <b>([0-9]+) Mbps") >>"%PSRVLOG%"
echo if ($m1.Success) { $dl = [int]$m1.Groups[1].Value } >>"%PSRVLOG%"
echo $m2 = [regex]::Match($pg, "upload ate <b>([0-9]+) Mbps") >>"%PSRVLOG%"
echo if ($m2.Success) { $ul = [int]$m2.Groups[1].Value } >>"%PSRVLOG%"
echo if ($dl -le 0 -and $ul -le 0) { $fim = "FALHA|este login nao tem limite de velocidade definido no painel" } else { $fim = "OK|" + [string]$dl + "|" + [string]$ul } >>"%PSRVLOG%"
echo } else { $fim = "FALHA|o servidor respondeu HTTP " + [string][int]$r2.StatusCode + " na pagina de teste" } >>"%PSRVLOG%"
echo } else { $fim = "FALHA|usuario ou senha invalidos, ou usuario bloqueado" } >>"%PSRVLOG%"
echo } catch { >>"%PSRVLOG%"
echo $msg = [string]$_.Exception.Message >>"%PSRVLOG%"
echo if ($_.Exception.InnerException) { $msg = [string]$_.Exception.InnerException.Message } >>"%PSRVLOG%"
echo $fim = "FALHA|" + $msg.Replace("|", "/") >>"%PSRVLOG%"
echo } >>"%PSRVLOG%"
echo Write-Output $fim >>"%PSRVLOG%"

if /i "%SRV_PRECONFIG%"=="sim" goto ABA9_MONTA

:ABA9_PERGUNTA
:: marca que os dados vieram do teclado do tecnico, e nao do .ini
set "SRV_DIGITOU=1"
echo.
echo   Deixe em branco (ENTER) o que nao for usar.
set "RESP9="
set "SRV_URL_IPV4="
set /p "RESP9=  URL IPv4  (ex http://200.10.1.5:8080): "
if defined RESP9 set "SRV_URL_IPV4=%RESP9:"=%"
set "RESP9="
set "SRV_URL_IPV6="
set /p "RESP9=  URL IPv6  (ex http://[2804:abc::1]:8080): "
if defined RESP9 set "SRV_URL_IPV6=%RESP9:"=%"
set "RESP9="
set /p "RESP9=  Usuario do servidor: "
if defined RESP9 set "SRV_LOGIN=%RESP9:"=%"
set "RESP9="
set /p "RESP9=  Senha: "
if defined RESP9 set "SRV_SENHA=%RESP9:"=%"

:ABA9_MONTA
set "SRV_T1="
set "SRV_T2="
if /i "%SRV_PREFERENCIA%"=="ipv4" set "SRV_T1=%SRV_URL_IPV4%"
if /i "%SRV_PREFERENCIA%"=="ipv6" set "SRV_T1=%SRV_URL_IPV6%"
if /i "%SRV_PREFERENCIA%"=="ambos" set "SRV_T1=%SRV_URL_IPV4%"
if /i "%SRV_PREFERENCIA%"=="ambos" set "SRV_T2=%SRV_URL_IPV6%"
:: joga fora o endereco de exemplo (SEU-IP / SEU-IPV6)
if defined SRV_T1 set "SRV_X=%SRV_T1:SEU-IP=%"
if defined SRV_T1 if not "%SRV_X%"=="%SRV_T1%" set "SRV_T1="
if defined SRV_T2 set "SRV_X=%SRV_T2:SEU-IP=%"
if defined SRV_T2 if not "%SRV_X%"=="%SRV_T2%" set "SRV_T2="
if not defined SRV_T1 if defined SRV_T2 set "SRV_T1=%SRV_T2%"
if not defined SRV_T1 goto ABA9_FALTA_URL
if "%SRV_T1%"=="%SRV_T2%" set "SRV_T2="
if not defined SRV_LOGIN goto ABA9_FALTA_LOGIN
if not defined SRV_SENHA goto ABA9_FALTA_LOGIN

:ABA9_TESTA
set "SRV_OK="
echo.
call :ABA9_LOGIN "%SRV_T1%"
if not defined SRV_OK if defined SRV_T2 call :ABA9_LOGIN "%SRV_T2%"
if defined SRV_OK goto ABA9_VEL
color 0E
echo.
echo   -----------------------------------------------------
echo   A ABA 9 nao conseguiu falar com o seu servidor.
echo   Motivo: %SRV_MOTIVO%
echo.
echo   Confira: o servidor.py esta ligado? a porta 8080 esta
echo   liberada no firewall? o usuario/senha estao certos?
echo   -----------------------------------------------------
choice /c TCS /n /m "  [T]entar de novo   [C]orrigir dados   [S]eguir sem a ABA 9: "
if errorlevel 3 goto ABA9_DESISTE
if errorlevel 2 goto ABA9_CORRIGE
color 0A
goto ABA9_TESTA

:ABA9_CORRIGE
color 0A
goto ABA9_PERGUNTA

:ABA9_FALTA_URL
color 0E
echo.
echo   [ABA 9] Falta o endereco do servidor.
color 0A
choice /c CS /n /m "  [C]orrigir agora   [S]eguir sem a ABA 9: "
if errorlevel 2 goto ABA9_DESISTE
goto ABA9_PERGUNTA

:ABA9_FALTA_LOGIN
color 0E
echo.
echo   [ABA 9] Falta o usuario ou a senha do servidor.
color 0A
choice /c CS /n /m "  [C]orrigir agora   [S]eguir sem a ABA 9: "
if errorlevel 2 goto ABA9_DESISTE
goto ABA9_PERGUNTA

:ABA9_PULOU
color 0A
echo.
echo   ABA 9 pulada a pedido do tecnico.
set "SRV_OK="
goto FIM_ABA9

:ABA9_DESISTE
color 0A
set "SRV_OK="
echo   ABA 9 desligada nesta rodada.
goto FIM_ABA9

:ABA9_VEL
:: login funcionou. Se o tecnico digitou os dados na mao,
:: grava no velocidade.ini para a proxima visita ja vir pronto.
if not defined SRV_DIGITOU goto ABA9_VEL_NAOSALVA
set "VEL_ACAO=SALVAR"
call :GRAVAR_CONFIG_VEL
set "SRV_DIGITOU="
:ABA9_VEL_NAOSALVA
set "SRV_SUGD=%SRV_MAXDL%"
if "%SRV_SUGD%"=="0" set "SRV_SUGD=%SRV_MAXUL%"
set "SRV_SUGU=%SRV_MAXUL%"
if "%SRV_SUGU%"=="0" set "SRV_SUGU=%SRV_MAXDL%"
set "SRV_MBPS="
set "SRV_MBPS_UP="
:: login sem teto de um dos lados: nem oferece aquele lado
if "%SRV_MAXDL%"=="0" set "SRV_DIRECAO=upload"
if "%SRV_MAXUL%"=="0" if /i not "%SRV_DIRECAO%"=="upload" set "SRV_DIRECAO=download"
if /i "%SRV_DIRECAO%"=="upload" goto ABA9_VEL_UP

:: ---- velocidade de DOWNLOAD ----
if /i "%SRV_VELOCIDADE%"=="perguntar" goto ABA9_VELD_PERG
set "SRV_MBPS=%SRV_VELOCIDADE%"
echo %SRV_MBPS%| findstr /r "^[1-9][0-9]*$" >nul || set "SRV_MBPS=%SRV_SUGD%"
goto ABA9_VELD_OK

:ABA9_VELD_PERG
echo.
echo   Velocidade de DOWNLOAD a pedir, em Mbps.
echo   Teto do login %SRV_LOGIN%: %SRV_MAXDL% Mbps de download.
echo   O servidor nunca passa do teto, mesmo pedindo mais.
set "RESP9="
set /p "RESP9=  Download em Mbps (ENTER = %SRV_SUGD%): "
if not defined RESP9 set "RESP9=%SRV_SUGD%"
echo %RESP9%| findstr /r "^[1-9][0-9]*$" >nul || goto ABA9_VELD_PERG
set "SRV_MBPS=%RESP9%"

:ABA9_VELD_OK
:: ---- conexoes ao mesmo tempo no DOWNLOAD ----
if /i not "%SRV_CONEX_DL%"=="perguntar" goto ABA9_CXD_OK
:ABA9_CXD_PERG
echo.
echo   Conexoes ao mesmo tempo no DOWNLOAD (1 a 8).
echo   1 = fluxo unico (parecido com baixar um arquivo so)
echo   4 = padrao, medida mais estavel
echo   A velocidade pedida e dividida entre elas.
set "RESP9="
set /p "RESP9=  Conexoes no download (ENTER = 4): "
if not defined RESP9 set "RESP9=4"
echo %RESP9%| findstr /r "^[1-8]$" >nul || goto ABA9_CXD_PERG
set "SRV_CONEX_DL=%RESP9%"
:ABA9_CXD_OK

:: ---- oferta do upload (so quando SRV_DIRECAO=perguntar) ----
if /i not "%SRV_DIRECAO%"=="perguntar" goto ABA9_VEL_UP
echo.
echo   O upload pode entrar junto com o download ou alternando com ele.
choice /c SN /n /m "  Testar UPLOAD tambem? [S]im / [N]ao: "
if errorlevel 2 goto ABA9_SO_DOWN
set "SRV_DIRECAO=ambos"
goto ABA9_VEL_UP

:ABA9_SO_DOWN
set "SRV_DIRECAO=download"
goto ABA9_VEL_OK

:ABA9_VEL_UP
:: ---- velocidade de UPLOAD ----
if /i "%SRV_DIRECAO%"=="download" goto ABA9_VEL_OK
if /i "%SRV_VELOCIDADE_UP%"=="perguntar" goto ABA9_VELU_PERG
set "SRV_MBPS_UP=%SRV_VELOCIDADE_UP%"
echo %SRV_MBPS_UP%| findstr /r "^[1-9][0-9]*$" >nul || set "SRV_MBPS_UP=%SRV_SUGU%"
goto ABA9_VEL_OK

:ABA9_VELU_PERG
echo.
echo   Velocidade de UPLOAD a pedir, em Mbps.
echo   Teto do login %SRV_LOGIN%: %SRV_MAXUL% Mbps de upload.
set "RESP9="
set /p "RESP9=  Upload em Mbps (ENTER = %SRV_SUGU%): "
if not defined RESP9 set "RESP9=%SRV_SUGU%"
echo %RESP9%| findstr /r "^[1-9][0-9]*$" >nul || goto ABA9_VELU_PERG
set "SRV_MBPS_UP=%RESP9%"

:ABA9_CXU
:: ---- conexoes ao mesmo tempo no UPLOAD ----
if /i not "%SRV_CONEX_UP%"=="perguntar" goto ABA9_CXU_OK
:ABA9_CXU_PERG
echo.
echo   Conexoes ao mesmo tempo no UPLOAD (1 a 8).
echo   1 = fluxo unico (parecido com enviar um arquivo so)
echo   4 = padrao, medida mais estavel
set "RESP9="
set /p "RESP9=  Conexoes no upload (ENTER = 4): "
if not defined RESP9 set "RESP9=4"
echo %RESP9%| findstr /r "^[1-8]$" >nul || goto ABA9_CXU_PERG
set "SRV_CONEX_UP=%RESP9%"
:ABA9_CXU_OK

:: ---- como rodar os dois sentidos (so quando acabou em "ambos") ----
if /i not "%SRV_DIRECAO%"=="ambos" goto ABA9_VEL_OK
if /i not "%SRV_MODO%"=="perguntar" goto ABA9_VEL_OK
echo.
echo   Como rodar download e upload?
echo.
echo   [A] ALTERNADO - um de cada vez, %SRV_BLOCO%s de cada, numa janela so.
echo       Mede cada sentido LIMPO: um nao rouba banda do outro.
echo       Use para saber a banda real de cada lado.
echo.
echo   [J] JUNTOS - os dois ao mesmo tempo, em duas janelas.
echo       Mostra o link com trafego nos dois sentidos: e assim que
echo       aparece bufferbloat e ONU sem folga de upstream.
echo       Os numeros saem MENORES que sozinhos - isso e esperado.
echo.
choice /c AJ /n /m "  Escolha [A]lternado / [J]untos: "
if errorlevel 2 (set "SRV_MODO=juntos") else (set "SRV_MODO=alternado")

:ABA9_VEL_OK
if not defined SRV_MBPS set "SRV_MBPS=%SRV_SUGD%"
if not defined SRV_MBPS_UP set "SRV_MBPS_UP=%SRV_SUGU%"
echo.
if /i "%SRV_MODO%"=="perguntar" set "SRV_MODO=alternado"
if /i "%SRV_DIRECAO%"=="download" echo   [OK] ABA 9 pronta: %SRV_URL%  -  download %SRV_MBPS% Mbps em %SRV_CONEX_DL% conexao(oes)
if /i "%SRV_DIRECAO%"=="upload" echo   [OK] ABA 9 pronta: %SRV_URL%  -  upload %SRV_MBPS_UP% Mbps em %SRV_CONEX_UP% conexao(oes)
if /i "%SRV_DIRECAO%"=="ambos" echo   [OK] ABA 9 pronta: %SRV_URL%  -  download %SRV_MBPS% Mbps / %SRV_CONEX_DL% cx  +  upload %SRV_MBPS_UP% Mbps / %SRV_CONEX_UP% cx
if /i "%SRV_DIRECAO%"=="ambos" if /i "%SRV_MODO%"=="juntos" echo        modo JUNTOS: os dois ao mesmo tempo, em duas janelas.
if /i "%SRV_DIRECAO%"=="ambos" if /i "%SRV_MODO%"=="alternado" echo        modo ALTERNADO: %SRV_BLOCO%s de download, %SRV_BLOCO%s de upload, numa janela.
set "SRV_AVISO="
if /i "%USAR_SPEED%"=="S" set "SRV_AVISO=1"
if /i "%USAR_FAST%"=="S" set "SRV_AVISO=1"
if not defined SRV_AVISO goto FIM_ABA9
color 0E
echo.
echo   [ATENCAO] ABA 9 junto com outro teste: o servidor proprio
echo   tambem gera trafego e pode afetar a comparacao de latencia.
color 0A

:FIM_ABA9
if not "%ETAPAS_COLETA%"=="CONFIRMADA" goto COLETA_INCOMPLETA
if not defined IP_ROTEADOR_CONFIRMADO goto COLETA_INCOMPLETA
if not "%GW%"=="%IP_ROTEADOR_CONFIRMADO%" goto COLETA_INCOMPLETA

:: LOCALIZA OS EXECUTAVEIS (so os que o tecnico quer usar)
set "SPEEDEXE="
set "FASTEXE="
set "SPEED_MOTIVO=desativado na escolha do tecnico"
set "FAST_MOTIVO=desativado na escolha do tecnico"
if /i not "%USAR_SPEED%"=="S" goto PULA_SPEED
echo Localizando o Speedtest...
set "SPEED_MOTIVO=executavel nao localizado"
call :LOCALIZAR SPEEDEXE "%NOME_SPEED%"
if defined SPEEDEXE set "SPEED_MOTIVO=executavel localizado, mas processo sem log"
if defined SPEEDEXE (echo   ^> speedtest: %SPEEDEXE%) else (echo   [AVISO] Speedtest nao localizado. Coloque o executavel junto do BAT para usa-lo.)
:PULA_SPEED
if /i not "%FAST_ATIVAR%"=="sim" goto PULA_FAST
if /i not "%USAR_FAST%"=="S" goto PULA_FAST
echo Localizando o Fast...
set "FAST_MOTIVO=executavel nao localizado"
call :LOCALIZAR FASTEXE "%NOME_FAST%"
if defined FASTEXE set "FAST_MOTIVO=executavel localizado, mas processo sem log"
if defined FASTEXE (echo   ^> fast     : %FASTEXE%) else (echo   [AVISO] Fast nao localizado. Coloque o executavel junto do BAT para usa-lo.)
:PULA_FAST
if /i "%USAR_SPEED%"=="N" echo   SPEEDTEST: nao sera executado (escolha do tecnico).
if /i "%FAST_ATIVAR%"=="sim" if /i "%USAR_FAST%"=="N" echo   FAST: nao sera executado (escolha do tecnico).
:: marca que havera saturacao proposital do link durante a coleta
set "SATURA=N"
:: so conta como saturacao se o programa foi realmente encontrado
if defined SPEEDEXE set "SATURA=S"
if defined FASTEXE set "SATURA=S"
:: aviso vale para QUALQUER conexao: cabo, Wi-Fi 5 GHz ou 2.4 GHz
if /i "%SATURA%"=="S" (
  color 0E
  echo.
  echo   -----------------------------------------------------
  echo   AVISO SOBRE O TESTE DE VELOCIDADE
  echo   Conexao informada: %CONEXAO%
  echo.
  echo   Os pings comecam primeiro para registrar uma referencia.
  echo   Durante a rodada o teste usa banda e pode elevar o ping.
  echo.
  echo   [SAT] indica teste ativo; NAO descarta falha sob carga.
  echo   Ping e perda sob carga terao uma analise separada.
  echo   A perda total continua entrando na classificacao geral.
  echo.
  echo   O teste sozinho nao identifica defeito na ONU.
  echo.
  echo   Para um veredito de latencia limpo, rode um teste
  echo   SEM speedtest ^(de preferencia no cabo^).
  echo   -----------------------------------------------------
  echo.
  color 0A
)
echo.

:: =========================================================
:: MONITOR DE PING COM BIP (ping_beep.ps1)
:: =========================================================
echo Preparando os monitores de ping...
set "PCTRL=%TEMP%\lr_controle_%STAMP%_%RANDOM%.ps1"
del "%PCTRL%" >nul 2>&1
echo function Initialize-LaudoControl([string]$Folder) { >>"%PCTRL%"
echo     $script:LaudoControlFolder=$Folder >>"%PCTRL%"
echo     [void][IO.Directory]::CreateDirectory($Folder) >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Register-LaudoProcess($Process,[string]$Role) { >>"%PCTRL%"
echo     $record=@{Id=$Process.Id;StartTicks=$Process.StartTime.ToUniversalTime().Ticks;Role=$Role} >>"%PCTRL%"
echo     $path=Join-Path $script:LaudoControlFolder ($Role+'_'+$Process.Id+'.json') >>"%PCTRL%"
echo     $tempPath=$path+'.tmp' >>"%PCTRL%"
echo     [IO.File]::WriteAllText($tempPath,($record^|ConvertTo-Json -Compress)) >>"%PCTRL%"
echo     if(Test-Path -LiteralPath $path){Remove-Item -LiteralPath $path -Force} >>"%PCTRL%"
echo     [IO.File]::Move($tempPath,$path) >>"%PCTRL%"
echo     return $path >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Register-LaudoWorker { >>"%PCTRL%"
echo     $process=Get-Process -Id $PID >>"%PCTRL%"
echo     try {$script:LaudoWorkerRecord=Register-LaudoProcess $process 'worker'} finally {$process.Dispose()} >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Unregister-LaudoWorker { >>"%PCTRL%"
echo     if($script:LaudoWorkerRecord){try{[IO.File]::Delete($script:LaudoWorkerRecord)}catch{}} >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Test-LaudoStop { >>"%PCTRL%"
echo     if(Test-Path -LiteralPath (Join-Path $script:LaudoControlFolder 'parar.flag')){return $true} >>"%PCTRL%"
echo     $heartbeat=Join-Path $script:LaudoControlFolder 'heartbeat.flag' >>"%PCTRL%"
echo     if(Test-Path -LiteralPath $heartbeat){ >>"%PCTRL%"
echo         if(((Get-Date)-(Get-Item -LiteralPath $heartbeat).LastWriteTime).TotalSeconds -gt 90){return $true} >>"%PCTRL%"
echo     } >>"%PCTRL%"
echo     return $false >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Invoke-LaudoNative([string]$Exe,[string]$Arguments,[scriptblock]$OnOut,[scriptblock]$OnError) { >>"%PCTRL%"
echo     $script:LaudoNativeInterrupted=$false >>"%PCTRL%"
echo     $script:LaudoNativeExitCode=-1 >>"%PCTRL%"
echo     if(Test-LaudoStop){$script:LaudoNativeInterrupted=$true;return} >>"%PCTRL%"
echo     $info=New-Object Diagnostics.ProcessStartInfo >>"%PCTRL%"
echo     $info.FileName=$Exe >>"%PCTRL%"
echo     $info.Arguments=$Arguments >>"%PCTRL%"
echo     $info.UseShellExecute=$false >>"%PCTRL%"
echo     $info.CreateNoWindow=$true >>"%PCTRL%"
echo     $info.RedirectStandardOutput=$true >>"%PCTRL%"
echo     $info.RedirectStandardError=$true >>"%PCTRL%"
echo     $process=New-Object Diagnostics.Process >>"%PCTRL%"
echo     $process.StartInfo=$info >>"%PCTRL%"
echo     $record=$null >>"%PCTRL%"
echo     $started=$false >>"%PCTRL%"
echo     try { >>"%PCTRL%"
echo         [void]$process.Start();$started=$true >>"%PCTRL%"
echo         $record=Register-LaudoProcess $process 'native' >>"%PCTRL%"
echo         $outTask=$process.StandardOutput.ReadLineAsync() >>"%PCTRL%"
echo         $errTask=$process.StandardError.ReadLineAsync() >>"%PCTRL%"
echo         while($null -ne $outTask -or $null -ne $errTask -or -not $process.HasExited){ >>"%PCTRL%"
echo             if(Test-LaudoStop){ >>"%PCTRL%"
echo                 $script:LaudoNativeInterrupted=$true >>"%PCTRL%"
echo                 if(-not $process.HasExited){try{$process.Kill()}catch{}} >>"%PCTRL%"
echo             } >>"%PCTRL%"
echo             $readSomething=$false >>"%PCTRL%"
echo             if($null -ne $outTask -and $outTask.IsCompleted){ >>"%PCTRL%"
echo                 $line=$outTask.GetAwaiter().GetResult() >>"%PCTRL%"
echo                 if($null -eq $line){$outTask=$null} >>"%PCTRL%"
echo                 else {^& $OnOut $line;$outTask=$process.StandardOutput.ReadLineAsync();$readSomething=$true} >>"%PCTRL%"
echo             } >>"%PCTRL%"
echo             if($null -ne $errTask -and $errTask.IsCompleted){ >>"%PCTRL%"
echo                 $line=$errTask.GetAwaiter().GetResult() >>"%PCTRL%"
echo                 if($null -eq $line){$errTask=$null} >>"%PCTRL%"
echo                 else {if($OnError){^& $OnError $line}else{^& $OnOut $line};$errTask=$process.StandardError.ReadLineAsync();$readSomething=$true} >>"%PCTRL%"
echo             } >>"%PCTRL%"
echo             if(-not $readSomething){Start-Sleep -Milliseconds 75} >>"%PCTRL%"
echo         } >>"%PCTRL%"
echo         $process.WaitForExit() >>"%PCTRL%"
echo         $script:LaudoNativeExitCode=$process.ExitCode >>"%PCTRL%"
echo     } finally { >>"%PCTRL%"
echo         if($started -and -not $process.HasExited){try{$process.Kill();[void]$process.WaitForExit(2000)}catch{}} >>"%PCTRL%"
echo         if($record){try{[IO.File]::Delete($record)}catch{}} >>"%PCTRL%"
echo         $process.Dispose() >>"%PCTRL%"
echo     } >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Get-LaudoAlive([string]$Folder) { >>"%PCTRL%"
echo     foreach($file in @(Get-ChildItem -LiteralPath $Folder -Filter '*.json' -File -ErrorAction SilentlyContinue)){ >>"%PCTRL%"
echo         $process=$null >>"%PCTRL%"
echo         try { >>"%PCTRL%"
echo             $record=Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop^|ConvertFrom-Json -ErrorAction Stop >>"%PCTRL%"
echo             if([int]$record.Id -eq $PID){continue} >>"%PCTRL%"
echo             $process=Get-Process -Id ([int]$record.Id) -ErrorAction Stop >>"%PCTRL%"
echo             if($process.StartTime.ToUniversalTime().Ticks -eq [long]$record.StartTicks -and -not $process.HasExited){ >>"%PCTRL%"
echo                 [pscustomobject]@{Process=$process;Record=$file.FullName} >>"%PCTRL%"
echo                 $process=$null >>"%PCTRL%"
echo             } else {try{[IO.File]::Delete($file.FullName)}catch{}} >>"%PCTRL%"
echo         } catch {try{[IO.File]::Delete($file.FullName)}catch{}} >>"%PCTRL%"
echo         finally {if($process){$process.Dispose()}} >>"%PCTRL%"
echo     } >>"%PCTRL%"
echo } >>"%PCTRL%"
echo function Stop-LaudoWorkers([string]$Folder,[int]$GraceSeconds=8) { >>"%PCTRL%"
echo     Initialize-LaudoControl $Folder >>"%PCTRL%"
echo     [IO.File]::WriteAllText((Join-Path $Folder 'parar.flag'),'parar') >>"%PCTRL%"
echo     $deadline=(Get-Date).AddSeconds($GraceSeconds) >>"%PCTRL%"
echo     $emptySince=$null >>"%PCTRL%"
echo     do { >>"%PCTRL%"
echo         $alive=@(Get-LaudoAlive $Folder) >>"%PCTRL%"
echo         $count=$alive.Count >>"%PCTRL%"
echo         foreach($item in $alive){$item.Process.Dispose()} >>"%PCTRL%"
echo         if($count -eq 0){ >>"%PCTRL%"
echo             if($null -eq $emptySince){$emptySince=Get-Date} >>"%PCTRL%"
echo             if(((Get-Date)-$emptySince).TotalMilliseconds -ge 750){return $true} >>"%PCTRL%"
echo         }else{$emptySince=$null} >>"%PCTRL%"
echo         Start-Sleep -Milliseconds 150 >>"%PCTRL%"
echo     } while((Get-Date) -lt $deadline) >>"%PCTRL%"
echo     # Forcar apenas PIDs registrados, confirmando a hora de inicio contra reutilizacao. >>"%PCTRL%"
echo     foreach($item in @(Get-LaudoAlive $Folder)){ >>"%PCTRL%"
echo         try {$item.Process.Kill();[void]$item.Process.WaitForExit(2000)}catch{} >>"%PCTRL%"
echo         finally {$item.Process.Dispose()} >>"%PCTRL%"
echo     } >>"%PCTRL%"
echo     $alive=@(Get-LaudoAlive $Folder) >>"%PCTRL%"
echo     $count=$alive.Count >>"%PCTRL%"
echo     foreach($item in $alive){$item.Process.Dispose()} >>"%PCTRL%"
echo     return ($count -eq 0) >>"%PCTRL%"
echo } >>"%PCTRL%"

set "PBEEP=%TEMP%\ping_beep_%STAMP%_%RANDOM%.ps1"
del "%PBEEP%" >nul 2>&1
echo param($alvo, $log, $limite, $qtd, $flag) >>"%PBEEP%"
echo . '%PCTRL%' >>"%PBEEP%"
echo function Get-LaudoPingSample([string]$line) { >>"%PBEEP%"
echo     if ($line -match '(?i)(encontrar o host^|find host^|unknown host^|could not resolve)') { >>"%PBEEP%"
echo         return [pscustomobject]@{Kind='DnsError'; Rtt=$null} >>"%PBEEP%"
echo     } >>"%PBEEP%"
echo     if ($line -match '(?i)(falha ger^|general fail^|transmit fail^|falha na transmiss)') { >>"%PBEEP%"
echo         return [pscustomobject]@{Kind='SendError'; Rtt=$null} >>"%PBEEP%"
echo     } >>"%PBEEP%"
echo     if ($line -match '(?i)(esgotad^|timed out^|inacess^|unreachable^|TTL expir(?:ed^|ad[oa])^|tempo de vida excedido)') { >>"%PBEEP%"
echo         return [pscustomobject]@{Kind='NoReply'; Rtt=$null} >>"%PBEEP%"
echo     } >>"%PBEEP%"
echo     if ($line -match '(?i)\b(?:time^|tempo^|tiempo^|temps^|zeit^|tijd^|czas^|timp)\s*[=^<]\s*([0-9]+)\s*ms\b') { >>"%PBEEP%"
echo         return [pscustomobject]@{Kind='Reply'; Rtt=[int]$Matches[1]} >>"%PBEEP%"
echo     } >>"%PBEEP%"
echo } >>"%PBEEP%"
echo Initialize-LaudoControl (Join-Path (Split-Path $log -Parent) '_controle') >>"%PBEEP%"
echo Register-LaudoWorker >>"%PBEEP%"
echo try { >>"%PBEEP%"
echo $stats=@{Timeout=0;High=0;SendError=0} >>"%PBEEP%"
echo if (-not $limite) { $limite = 100 } >>"%PBEEP%"
echo if (-not $qtd) { $qtd = (%MINUTOS_RECOMENDADOS% * 60) } >>"%PBEEP%"


echo $ver = "IPv4" >>"%PBEEP%"
echo if ($flag -eq "6") { $ver = "IPv6" } >>"%PBEEP%"
echo $pastaLog = Split-Path $log -Parent >>"%PBEEP%"
echo $sat1 = Join-Path $pastaLog '_sat_speed.flag' >>"%PBEEP%"
echo $sat2 = Join-Path $pastaLog '_sat_fast.flag' >>"%PBEEP%"

echo Add-Content -Path $log -Value ("=== PING " + $alvo + " " + $ver + " limite " + $limite + "ms ===") >>"%PBEEP%"
echo $argos = @() >>"%PBEEP%"
echo if ($flag -eq "6") { $argos += "-6" } >>"%PBEEP%"
echo if ($flag -eq "4") { $argos += "-4" } >>"%PBEEP%"
echo $argos += $alvo >>"%PBEEP%"
echo $argos += "-n" >>"%PBEEP%"
echo $argos += "$qtd" >>"%PBEEP%"
echo Invoke-LaudoNative -Exe (Join-Path $env:SystemRoot 'System32\PING.EXE') -Arguments ($argos -join ' ') -OnOut { param($linha) >>"%PBEEP%"


echo $emSat = ((Test-Path $sat1) -or (Test-Path $sat2)) >>"%PBEEP%"
echo if ($emSat) { $linha = "[SAT] " + $linha } >>"%PBEEP%"
echo Write-Host $linha >>"%PBEEP%"
echo Add-Content -Path $log -Value $linha >>"%PBEEP%"
echo $sample = Get-LaudoPingSample $linha >>"%PBEEP%"
echo if (-not $sample) { return } >>"%PBEEP%"
echo if ($sample.Kind -eq 'SendError') { >>"%PBEEP%"
echo     $stats.SendError++ >>"%PBEEP%"
echo     Write-Host '   *** FALHA DE ENVIO NO WINDOWS ***' -ForegroundColor Yellow >>"%PBEEP%"
echo     return >>"%PBEEP%"
echo } >>"%PBEEP%"
echo if ($emSat) { return } >>"%PBEEP%"
echo if ($sample.Kind -eq 'NoReply') { >>"%PBEEP%"
echo     $stats.Timeout++ >>"%PBEEP%"
echo     try { [console]::beep(2200,500) } catch {} >>"%PBEEP%"
echo     try { [console]::beep(2200,500) } catch {} >>"%PBEEP%"
echo     Write-Host '   *** SEM RESPOSTA ICMP ***' -ForegroundColor Red >>"%PBEEP%"
echo } elseif ($sample.Kind -eq 'Reply' -and $sample.Rtt -ge $limite) { >>"%PBEEP%"
echo     $stats.High++ >>"%PBEEP%"
echo     try { [console]::beep(1600,400) } catch {} >>"%PBEEP%"
echo     Write-Host ('   *** PING ALTO ' + $sample.Rtt + 'ms ***') -ForegroundColor Yellow >>"%PBEEP%"
echo } >>"%PBEEP%"
echo } >>"%PBEEP%"
echo Add-Content -Path $log -Value ('=== FIM sem_resposta_fora_sat=' + $stats.Timeout + ' erro_envio=' + $stats.SendError + ' ping_alto_fora_sat=' + $stats.High + ' ===') >>"%PBEEP%"
echo Write-Host ('RESUMO ' + $alvo + ' ' + $ver + ' : sem resposta fora SAT=' + $stats.Timeout + '  erro de envio=' + $stats.SendError + '  ping alto fora SAT=' + $stats.High) -ForegroundColor Cyan >>"%PBEEP%"
echo } finally { Unregister-LaudoWorker } >>"%PBEEP%"
echo exit 0 >>"%PBEEP%"

:: =========================================================
:: ESPERA COM Ctrl+C / F (aguardar.ps1)
:: =========================================================
set "PWAIT=%TEMP%\aguardar_%STAMP%_%RANDOM%.ps1"
del "%PWAIT%" >nul 2>&1
echo param($segundos, $gw, $alvo, $mins, $tec, $conx, $controlFolder) >>"%PWAIT%"
echo if (-not $segundos) { $segundos = (%MINUTOS_RECOMENDADOS% * 60) } >>"%PWAIT%"
echo $keys=$false; try { if (-not [Console]::IsInputRedirected) { $oldKeys=[Console]::TreatControlCAsInput; [Console]::TreatControlCAsInput=$true; $keys=$true } } catch {} >>"%PWAIT%"
echo $hb = Join-Path $controlFolder 'heartbeat.flag' >>"%PWAIT%"
echo $total = [int]$segundos >>"%PWAIT%"
echo $clock = [Diagnostics.Stopwatch]::StartNew() >>"%PWAIT%"
echo $durFile = Join-Path $controlFolder 'tempo_seg.txt' >>"%PWAIT%"
echo function Get-LaudoPingSample([string]$line) { >>"%PWAIT%"
echo     if ($line -match '(?i)(encontrar o host^|find host^|unknown host^|could not resolve)') { >>"%PWAIT%"
echo         return [pscustomobject]@{Kind='DnsError'; Rtt=$null} >>"%PWAIT%"
echo     } >>"%PWAIT%"
echo     if ($line -match '(?i)(falha ger^|general fail^|transmit fail^|falha na transmiss)') { >>"%PWAIT%"
echo         return [pscustomobject]@{Kind='SendError'; Rtt=$null} >>"%PWAIT%"
echo     } >>"%PWAIT%"
echo     if ($line -match '(?i)(esgotad^|timed out^|inacess^|unreachable^|TTL expir(?:ed^|ad[oa])^|tempo de vida excedido)') { >>"%PWAIT%"
echo         return [pscustomobject]@{Kind='NoReply'; Rtt=$null} >>"%PWAIT%"
echo     } >>"%PWAIT%"
echo     if ($line -match '(?i)\b(?:time^|tempo^|tiempo^|temps^|zeit^|tijd^|czas^|timp)\s*[=^<]\s*([0-9]+)\s*ms\b') { >>"%PWAIT%"
echo         return [pscustomobject]@{Kind='Reply'; Rtt=[int]$Matches[1]} >>"%PWAIT%"
echo     } >>"%PWAIT%"
echo } >>"%PWAIT%"
echo function Get-QuickView([string]$file,[string]$target) { >>"%PWAIT%"
echo     $sent=0; $lost=0; $errors=0; $sat=0; $satLost=0 >>"%PWAIT%"
echo     try { >>"%PWAIT%"
echo         foreach ($line in [IO.File]::ReadAllLines($file)) { >>"%PWAIT%"
echo             $sample=Get-LaudoPingSample $line >>"%PWAIT%"
echo             if (-not $sample) { continue } >>"%PWAIT%"
echo             if ($sample.Kind -in @('SendError','DnsError')) { $errors++; continue } >>"%PWAIT%"
echo             $sent++ >>"%PWAIT%"
echo             $underLoad=$line.StartsWith('[SAT]') >>"%PWAIT%"
echo             if ($underLoad) { $sat++ } >>"%PWAIT%"
echo             if ($sample.Kind -eq 'NoReply') { >>"%PWAIT%"
echo                 $lost++ >>"%PWAIT%"
echo                 if ($underLoad) { $satLost++ } >>"%PWAIT%"
echo             } >>"%PWAIT%"
echo         } >>"%PWAIT%"
echo     } catch { return ('  '+$target+': aguardando log') } >>"%PWAIT%"
echo     if (-not $sent) { return ('  '+$target+': sem amostras. Erros locais: '+$errors) } >>"%PWAIT%"
echo     $pct=100.0*$lost/$sent >>"%PWAIT%"
echo     $phase=if ($sat) { [string]$satLost+'/'+$sat } else { 'n/d' } >>"%PWAIT%"
echo     return ('  {0}: perda {1}/{2} ({3}%%). Em SAT: {4}. Erros locais: {5}' -f $target,$lost,$sent,($pct.ToString('0.##',[Globalization.CultureInfo]::GetCultureInfo('pt-BR'))),$phase,$errors) >>"%PWAIT%"
echo } >>"%PWAIT%"
echo $quick=($env:TRIAGEM_RAPIDA -eq 'S') >>"%PWAIT%"
echo $nextView=[datetime]::MinValue >>"%PWAIT%"
echo try { >>"%PWAIT%"
echo while ($clock.Elapsed.TotalSeconds -lt $total) { >>"%PWAIT%"
echo try { Set-Content -Path $hb -Value ([string](Get-Date).Ticks) -ErrorAction SilentlyContinue } catch {} >>"%PWAIT%"
echo $rest = [int][math]::Ceiling($total - $clock.Elapsed.TotalSeconds) >>"%PWAIT%"
echo if ($rest -lt 0) { $rest = 0 } >>"%PWAIT%"
echo $m = [int][math]::Floor($rest / 60) >>"%PWAIT%"
echo $s = $rest - ($m * 60) >>"%PWAIT%"
echo Clear-Host >>"%PWAIT%"
echo Write-Host "=====================================================" >>"%PWAIT%"
echo Write-Host ("       LAUDO DE REDE v%VER% - Tecnico: " + $tec) >>"%PWAIT%"
echo Write-Host "=====================================================" >>"%PWAIT%"
echo Write-Host ("  Roteador : " + $gw) >>"%PWAIT%"
echo Write-Host ("  Internet : " + $alvo) >>"%PWAIT%"
echo Write-Host ("  Conexao  : " + $conx) >>"%PWAIT%"
echo Write-Host ("  Teste de : " + $mins + " minutos") >>"%PWAIT%"
echo Write-Host ("  TEMPO RESTANTE: " + ("{0:00}:{1:00}" -f $m, $s)) >>"%PWAIT%"
echo if ($quick) { >>"%PWAIT%"
echo     if ((Get-Date) -ge $nextView) { >>"%PWAIT%"
echo         $dir=Split-Path $controlFolder -Parent >>"%PWAIT%"
echo         $viewRouter=Get-QuickView (Join-Path $dir 'ping_modem.txt') 'Roteador' >>"%PWAIT%"
echo         $viewWeb=Get-QuickView (Join-Path $dir 'ping_internet.txt') 'Internet' >>"%PWAIT%"
echo         $nextView=(Get-Date).AddSeconds(5) >>"%PWAIT%"
echo     } >>"%PWAIT%"
echo     Write-Host '  TRIAGEM RAPIDA - previa a cada 5 s. Confirme em %MINUTOS_RECOMENDADOS% minutos.' -ForegroundColor Yellow >>"%PWAIT%"
echo     Write-Host $viewRouter >>"%PWAIT%"
echo     Write-Host $viewWeb >>"%PWAIT%"
echo } >>"%PWAIT%"
echo if ($keys) { >>"%PWAIT%"
echo Write-Host "  Aperte F para encerrar agora e gerar o laudo." -ForegroundColor Green >>"%PWAIT%"
echo Write-Host "  Nesta janela, Ctrl+C tambem encerra e gera o laudo." -ForegroundColor Yellow >>"%PWAIT%"
echo } else { Write-Host '  Teclado indisponivel. Encerramento automatico no fim do tempo.' } >>"%PWAIT%"
echo Write-Host "=====================================================" >>"%PWAIT%"
echo $nextTick = $total - $rest + 1 >>"%PWAIT%"
echo while ($clock.Elapsed.TotalSeconds -lt $nextTick) { >>"%PWAIT%"
echo if ($keys -and [Console]::KeyAvailable) { >>"%PWAIT%"
echo $k = [Console]::ReadKey($true) >>"%PWAIT%"
echo if ($k.Key -eq 'F') { return } >>"%PWAIT%"
echo if (($k.Modifiers -band [ConsoleModifiers]::Control) -and ($k.Key -eq 'C')) { return } >>"%PWAIT%"
echo } >>"%PWAIT%"
echo Start-Sleep -Milliseconds 80 >>"%PWAIT%"
echo } >>"%PWAIT%"
echo } >>"%PWAIT%"
echo } finally { >>"%PWAIT%"
echo if ($keys) { try { [Console]::TreatControlCAsInput=$oldKeys } catch {} } >>"%PWAIT%"
echo $dec = [int][math]::Floor($clock.Elapsed.TotalSeconds) >>"%PWAIT%"
echo try { [System.IO.File]::WriteAllText($durFile, [string]$dec) } catch {} >>"%PWAIT%"
echo } >>"%PWAIT%"

if /i not "%SATURA%"=="S" goto INICIAR_MONITORES
set "PVEL=%TEMP%\lr_velocidade_%STAMP%_%RANDOM%.ps1"
del "%PVEL%" >nul 2>&1
echo param([string]$ControlScript,[string]$Exe,[string]$ArgumentLine,[string]$Pasta,[string]$Tipo,[int]$Intervalo,[int]$EsperaInicial=0) >>"%PVEL%"
echo $ErrorActionPreference='Stop' >>"%PVEL%"
echo . $ControlScript >>"%PVEL%"
echo Initialize-LaudoControl (Join-Path $Pasta '_controle') >>"%PVEL%"
echo Register-LaudoWorker >>"%PVEL%"
echo $log=Join-Path $Pasta $(if($Tipo -eq 'speed'){'speedlog.txt'}else{'fastlog.txt'}) >>"%PVEL%"
echo $flag=Join-Path $Pasta ('_sat_'+$Tipo+'.flag') >>"%PVEL%"
echo $name=if($Tipo -eq 'speed'){'SPEEDTEST'}else{'FAST'} >>"%PVEL%"
echo $lockPath=Join-Path $script:LaudoControlFolder 'velocidade.lock' >>"%PVEL%"
echo function Wait-LaudoSpeed([int]$seconds) { >>"%PVEL%"
echo     $watch=[Diagnostics.Stopwatch]::StartNew() >>"%PVEL%"
echo     while($watch.Elapsed.TotalSeconds -lt $seconds -and -not (Test-LaudoStop)){Start-Sleep -Milliseconds 150} >>"%PVEL%"
echo } >>"%PVEL%"
echo function Lock-LaudoSpeed { >>"%PVEL%"
echo     while(-not (Test-LaudoStop)){ >>"%PVEL%"
echo         try { return [IO.File]::Open($lockPath,'OpenOrCreate','ReadWrite','None') } >>"%PVEL%"
echo         catch [IO.IOException] { >>"%PVEL%"
echo             if (($_.Exception.GetBaseException().HResult -band 65535) -ne 32) { throw } >>"%PVEL%"
echo             Start-Sleep -Milliseconds 150 >>"%PVEL%"
echo         } >>"%PVEL%"
echo     } >>"%PVEL%"
echo } >>"%PVEL%"
echo $encoding=New-Object Text.UTF8Encoding($false) >>"%PVEL%"
echo $stream=New-Object IO.FileStream($log,[IO.FileMode]::Append,[IO.FileAccess]::Write,[IO.FileShare]::ReadWrite) >>"%PVEL%"
echo $writer=New-Object IO.StreamWriter($stream,$encoding) >>"%PVEL%"
echo $writer.AutoFlush=$true >>"%PVEL%"
echo try { >>"%PVEL%"
echo     if($EsperaInicial -gt 0){ >>"%PVEL%"
echo         Write-Host ('Pings em coleta. Primeira rodada em cerca de '+$EsperaInicial+' s.') >>"%PVEL%"
echo         Wait-LaudoSpeed $EsperaInicial >>"%PVEL%"
echo     } >>"%PVEL%"
echo     while(-not (Test-LaudoStop)){ >>"%PVEL%"
echo         $lease=Lock-LaudoSpeed >>"%PVEL%"
echo         if($null -eq $lease){break} >>"%PVEL%"
echo         try { >>"%PVEL%"
echo             if(Test-LaudoStop){break} >>"%PVEL%"
echo             $writer.WriteLine('-----------------------------') >>"%PVEL%"
echo             $writer.WriteLine($name+' EM '+(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) >>"%PVEL%"
echo             [IO.File]::WriteAllText($flag,'ativo') >>"%PVEL%"
echo             $capture={param($line) $writer.WriteLine($line);Write-Host $line} >>"%PVEL%"
echo             Invoke-LaudoNative -Exe $Exe -Arguments $ArgumentLine -OnOut $capture -OnError $capture >>"%PVEL%"
echo             if($script:LaudoNativeInterrupted){$writer.WriteLine('[RODADA INTERROMPIDA]')} >>"%PVEL%"
echo             elseif($script:LaudoNativeExitCode -eq 0){$writer.WriteLine('[RODADA CONCLUIDA codigo=0]')} >>"%PVEL%"
echo             else {$writer.WriteLine('[RODADA COM ERRO codigo='+$script:LaudoNativeExitCode+']')} >>"%PVEL%"
echo         } catch {$writer.WriteLine('[RODADA COM ERRO] '+$_.Exception.Message)} >>"%PVEL%"
echo         finally { >>"%PVEL%"
echo             try{[IO.File]::Delete($flag)}catch{} >>"%PVEL%"
echo             $lease.Dispose() >>"%PVEL%"
echo             $writer.Flush() >>"%PVEL%"
echo         } >>"%PVEL%"
echo         Wait-LaudoSpeed ([math]::Max(5,$Intervalo)) >>"%PVEL%"
echo     } >>"%PVEL%"
echo } finally { >>"%PVEL%"
echo     $writer.Dispose() >>"%PVEL%"
echo     try{[IO.File]::Delete($flag)}catch{} >>"%PVEL%"
echo     Unregister-LaudoWorker >>"%PVEL%"
echo } >>"%PVEL%"
echo exit 0 >>"%PVEL%"
:INICIAR_MONITORES
if not "%ETAPAS_COLETA%"=="CONFIRMADA" goto COLETA_INCOMPLETA
if not defined IP_ROTEADOR_CONFIRMADO goto COLETA_INCOMPLETA
if not "%GW%"=="%IP_ROTEADOR_CONFIRMADO%" goto COLETA_INCOMPLETA
call :VERIFICAR_CONEXAO_UNICA INICIAR
if errorlevel 1 goto ENCERRAR_CONEXAO
break>"%CTL%\heartbeat.flag" 2>nul
:: ABAS 1 a 6 - PINGS AO VIVO COM BIP
echo Abrindo as abas de ping com BIP...

start "LAUDO_PING_MODEM"    cmd /d /c color 0A ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%IP_ROTEADOR_CONFIRMADO%" "%LAUDO%\ping_modem.txt" %LIMITE_ROTEADOR% %QTD_PING% ^& exit 0
start "LAUDO_PING_INTERNET" cmd /d /c color 0E ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%ALVO_INTERNET%" "%LAUDO%\ping_internet.txt" %LIMITE_INTERNET% %QTD_PING% 4 ^& exit 0
start "LAUDO_PING_SERVIDOR" cmd /d /c color 0B ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%SERVIDOR%" "%LAUDO%\ping_servidor.txt" %LIMITE_SERVIDOR% %QTD_PING% ^& exit 0

if defined ALVO_EXTRA (
  start "LAUDO_PING_EXTRA" cmd /d /c color 0C ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%ALVO_EXTRA%" "%LAUDO%\ping_extra.txt" %LIMITE_EXTRA% %QTD_PING% 4 ^& exit 0
)

if "%TEM_IPV6%"=="1" (
  start "LAUDO_PING_IPV6" cmd /d /c color 0F ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%IPV6_USADO%" "%LAUDO%\ping_ipv6.txt" %LIMITE_IPV6% %QTD_PING% 6 ^& exit 0
) else (
  echo   [INFO] IPv6 nao confirmado - abas 5 e 6 nao foram abertas.
)

if defined ALVO_EXTRA_IPV6 if "%TEM_IPV6%"=="1" (
  start "LAUDO_PING_EXTRA6" cmd /d /c color 09 ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PBEEP%" "%ALVO_EXTRA_IPV6%" "%LAUDO%\ping_extra6.txt" %LIMITE_EXTRA_IPV6% %QTD_PING% 6 ^& exit 0
)
echo.

set "ESPERA_VEL=30"
if defined QTD_PING if !QTD_PING! LSS 120 set "ESPERA_VEL=15"
if "%SATURA%"=="S" echo   Pings em coleta. Primeira rodada de velocidade apos %ESPERA_VEL%s.
if defined SPEEDEXE (
  set "speed_BAT=%TEMP%\speed_loop_%STAMP%_%RANDOM%.bat"
  > "!speed_BAT!" (
    echo @echo off
    echo chcp 65001 ^>nul
    echo title LAUDO_SPEED
    echo color 0B
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%PVEL%" -ControlScript "%PCTRL%" -Exe "%SPEEDEXE%" -ArgumentLine " %SPEEDARGS%" -Pasta "%LAUDO%" -Tipo speed -Intervalo %INTERVALO_SPEED% -EsperaInicial %ESPERA_VEL%
    echo exit /b 0
  )
  start "LAUDO_SPEED" cmd /d /c call "!speed_BAT!"
)
if /i "%FAST_ATIVAR%"=="sim" if defined FASTEXE (
  set "fast_BAT=%TEMP%\fast_loop_%STAMP%_%RANDOM%.bat"
  > "!fast_BAT!" (
    echo @echo off
    echo chcp 65001 ^>nul
    echo title LAUDO_FAST
    echo color 0D
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%PVEL%" -ControlScript "%PCTRL%" -Exe "%FASTEXE%" -ArgumentLine " %FASTARGS%" -Pasta "%LAUDO%" -Tipo fast -Intervalo %INTERVALO_FAST% -EsperaInicial %ESPERA_VEL%
    echo exit /b 0
  )
  start "LAUDO_FAST" cmd /d /c call "!fast_BAT!"
)

:: ABA 9 - LOOP DO SERVIDOR PROPRIO (constante, sem marcar [SAT])
if not defined SRV_OK goto ABA9_SEM_JANELA
set "PSRV=%TEMP%\srv_speed_%STAMP%_%RANDOM%.ps1"
del "%PSRV%" >nul 2>&1
echo param($base, $usuario, $senha, $mbps, $mbpsUp, $direcao, $logf, $cxDl, $cxUp, $segBloco) >>"%PSRV%"
echo . '%PCTRL%' >>"%PSRV%"
echo Initialize-LaudoControl (Join-Path (Split-Path $logf -Parent) '_controle') >>"%PSRV%"
echo Register-LaudoWorker >>"%PSRV%"
echo try { >>"%PSRV%"
echo $ErrorActionPreference = "SilentlyContinue" >>"%PSRV%"
echo [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 >>"%PSRV%"
echo [Net.ServicePointManager]::DefaultConnectionLimit = 64 >>"%PSRV%"
echo [Net.ServicePointManager]::Expect100Continue = $false >>"%PSRV%"
echo Add-Type -AssemblyName System.Net.Http >>"%PSRV%"
echo $base = ([string]$base).TrimEnd("/") >>"%PSRV%"
echo $alvo = [int]$mbps >>"%PSRV%"
echo $alvoUp = [int]$mbpsUp >>"%PSRV%"
echo if ($alvoUp -le 0) { $alvoUp = $alvo } >>"%PSRV%"
echo $dirCfg = ([string]$direcao).ToLower() >>"%PSRV%"
echo $conxD = [int]$cxDl >>"%PSRV%"
echo if ($conxD -lt 1) { $conxD = 1 } >>"%PSRV%"
echo if ($conxD -gt 8) { $conxD = 8 } >>"%PSRV%"
echo $conxU = [int]$cxUp >>"%PSRV%"
echo if ($conxU -lt 1) { $conxU = 1 } >>"%PSRV%"
echo if ($conxU -gt 8) { $conxU = 8 } >>"%PSRV%"
echo $bloco = [int]$segBloco >>"%PSRV%"
echo if ($bloco -lt 5) { $bloco = 60 } >>"%PSRV%"
echo $q = [char]34 >>"%PSRV%"
echo $hbArq = Join-Path $script:LaudoControlFolder "heartbeat.flag" >>"%PSRV%"
echo $viuHb = $false >>"%PSRV%"
echo $efeD = 0.0 >>"%PSRV%"
echo $efeU = 0.0 >>"%PSRV%"
echo $avisou = "" >>"%PSRV%"
echo $segD = 0.0 >>"%PSRV%"
echo $bytesD = [long]0 >>"%PSRV%"
echo $melhorD = 0.0 >>"%PSRV%"
echo $piorD = 0.0 >>"%PSRV%"
echo $segU = 0.0 >>"%PSRV%"
echo $bytesU = [long]0 >>"%PSRV%"
echo $melhorU = 0.0 >>"%PSRV%"
echo $piorU = 0.0 >>"%PSRV%"
echo $h = New-Object System.Net.Http.HttpClientHandler >>"%PSRV%"
echo $h.AllowAutoRedirect = $false >>"%PSRV%"
echo $h.UseCookies = $true >>"%PSRV%"
echo $h.CookieContainer = New-Object System.Net.CookieContainer >>"%PSRV%"
echo $h.MaxConnectionsPerServer = 64 >>"%PSRV%"
echo $cli = New-Object System.Net.Http.HttpClient($h) >>"%PSRV%"
echo $cli.Timeout = [TimeSpan]::FromSeconds(30) >>"%PSRV%"
echo function Vivo { >>"%PSRV%"
echo if (Test-LaudoStop) { return $false } >>"%PSRV%"
echo if (-not $script:viuHb) { >>"%PSRV%"
echo if (Test-Path $script:hbArq) { $script:viuHb = $true } >>"%PSRV%"
echo return $true >>"%PSRV%"
echo } >>"%PSRV%"
echo if (-not (Test-Path $script:hbArq)) { return $false } >>"%PSRV%"
echo $idade = ((Get-Date) - (Get-Item $script:hbArq).LastWriteTime).TotalSeconds >>"%PSRV%"
echo if ($idade -gt 90) { return $false } >>"%PSRV%"
echo return $true >>"%PSRV%"
echo } >>"%PSRV%"
echo function Anota($txt) { >>"%PSRV%"
echo Write-Host $txt >>"%PSRV%"
echo try { Add-Content -Path $script:logf -Value $txt } catch { } >>"%PSRV%"
echo } >>"%PSRV%"
echo function Fmt($v) { >>"%PSRV%"
echo return ("{0:0.0}" -f [double]$v) >>"%PSRV%"
echo } >>"%PSRV%"
echo function Hora { >>"%PSRV%"
echo return ("[" + (Get-Date).ToString("HH:mm:ss") + "]  ") >>"%PSRV%"
echo } >>"%PSRV%"
echo function Entrar { >>"%PSRV%"
echo try { >>"%PSRV%"
echo $corpo = "username=" + [uri]::EscapeDataString([string]$usuario) + "&password=" + [uri]::EscapeDataString([string]$senha) >>"%PSRV%"
echo $sc = New-Object System.Net.Http.StringContent($corpo, [System.Text.Encoding]::UTF8, "application/x-www-form-urlencoded") >>"%PSRV%"
echo $r = $cli.PostAsync(($base + "/login"), $sc).Result >>"%PSRV%"
echo foreach ($c in $h.CookieContainer.GetCookies([Uri]$base)) { if ($c.Name -eq "sid") { return $true } } >>"%PSRV%"
echo } catch { } >>"%PSRV%"
echo return $false >>"%PSRV%"
echo } >>"%PSRV%"
echo function Comecar($dir) { >>"%PSRV%"
echo try { >>"%PSRV%"
echo $pedido = $alvo >>"%PSRV%"
echo if ($dir -eq "upload") { $pedido = $alvoUp } >>"%PSRV%"
echo $j = "{" + $q + "direction" + $q + ":" + $q + $dir + $q + "," + $q + "mbps" + $q + ":" + [string]$pedido + "}" >>"%PSRV%"
echo $sc = New-Object System.Net.Http.StringContent($j, [System.Text.Encoding]::UTF8, "application/json") >>"%PSRV%"
echo $r = $cli.PostAsync(($base + "/test/start"), $sc).Result >>"%PSRV%"
echo $txt = [string]$r.Content.ReadAsStringAsync().Result >>"%PSRV%"
echo $o = ConvertFrom-Json -InputObject $txt >>"%PSRV%"
echo $efe = 0.0 >>"%PSRV%"
echo if ($o.mbps) { $efe = [double]$o.mbps } >>"%PSRV%"
echo if ($dir -eq "upload") { $script:efeU = $efe } else { $script:efeD = $efe } >>"%PSRV%"
echo if ($efe -gt 0 -and $efe -lt $pedido -and -not $script:avisou.Contains($dir)) { >>"%PSRV%"
echo $script:avisou = $script:avisou + $dir >>"%PSRV%"
echo Anota ((Hora) + "[INFO] o servidor limitou o " + $dir + " a " + (Fmt $efe) + " Mbps - teto deste login.") >>"%PSRV%"
echo } >>"%PSRV%"
echo if ($o.test_id) { return [string]$o.test_id } >>"%PSRV%"
echo if ($o.error) { Anota ((Hora) + "[SERVIDOR] " + [string]$o.error) } >>"%PSRV%"
echo } catch { } >>"%PSRV%"
echo return "" >>"%PSRV%"
echo } >>"%PSRV%"
echo function Parar($id) { >>"%PSRV%"
echo try { >>"%PSRV%"
echo $j = "{" + $q + "test_id" + $q + ":" + $q + $id + $q + "}" >>"%PSRV%"
echo $sc = New-Object System.Net.Http.StringContent($j, [System.Text.Encoding]::UTF8, "application/json") >>"%PSRV%"
echo $r = $cli.PostAsync(($base + "/test/stop"), $sc).Result >>"%PSRV%"
echo $nada = [string]$r.Content.ReadAsStringAsync().Result >>"%PSRV%"
echo } catch { } >>"%PSRV%"
echo } >>"%PSRV%"
echo function FaseDown($id, $limiteSeg, $nconx) { >>"%PSRV%"
echo $tot = [long]0 >>"%PSRV%"
echo $b5 = [long]0 >>"%PSRV%"
echo $t5 = 0.0 >>"%PSRV%"
echo $b30 = [long]0 >>"%PSRV%"
echo $t30 = 0.0 >>"%PSRV%"
echo $sts = New-Object System.Collections.ArrayList >>"%PSRV%"
echo $resps = New-Object System.Collections.ArrayList >>"%PSRV%"
echo $bufs = New-Object System.Collections.ArrayList >>"%PSRV%"
echo $sw = [System.Diagnostics.Stopwatch]::StartNew() >>"%PSRV%"
echo try { >>"%PSRV%"
echo for ($i = 0; $i -lt $nconx; $i++) { >>"%PSRV%"
echo $url = $base + "/download?test_id=" + $id + "&n=" + [string]$nconx >>"%PSRV%"
echo $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, $url) >>"%PSRV%"
echo $resp = $cli.SendAsync($req, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).Result >>"%PSRV%"
echo if (-not $resp.IsSuccessStatusCode) { >>"%PSRV%"
echo Anota ((Hora) + "[ERRO] o servidor recusou o download - HTTP " + [string][int]$resp.StatusCode) >>"%PSRV%"
echo Start-Sleep -Seconds 3 >>"%PSRV%"
echo break >>"%PSRV%"
echo } >>"%PSRV%"
echo $nada = $resps.Add($resp) >>"%PSRV%"
echo $nada = $sts.Add($resp.Content.ReadAsStreamAsync().Result) >>"%PSRV%"
echo $nada = $bufs.Add((New-Object byte[] 65536)) >>"%PSRV%"
echo } >>"%PSRV%"
echo $abertas = $sts.Count >>"%PSRV%"
echo if ($abertas -gt 0) { >>"%PSRV%"
echo while ($true) { >>"%PSRV%"
echo $tarefas = New-Object System.Collections.ArrayList >>"%PSRV%"
echo for ($i = 0; $i -lt $abertas; $i++) { $nada = $tarefas.Add($sts[$i].ReadAsync($bufs[$i], 0, 65536)) } >>"%PSRV%"
echo [System.Threading.Tasks.Task]::WaitAll([System.Threading.Tasks.Task[]]$tarefas.ToArray()) >>"%PSRV%"
echo $lidos = 0 >>"%PSRV%"
echo for ($i = 0; $i -lt $abertas; $i++) { $lidos = $lidos + [int]$tarefas[$i].Result } >>"%PSRV%"
echo if ($lidos -le 0) { break } >>"%PSRV%"
echo $tot = $tot + $lidos >>"%PSRV%"
echo $seg = $sw.Elapsed.TotalSeconds >>"%PSRV%"
echo if (($seg - $t5) -ge 5) { >>"%PSRV%"
echo $v5 = ($tot - $b5) * 8.0 / 1000000.0 / ($seg - $t5) >>"%PSRV%"
echo Write-Host ("  DOWNLOAD   " + (Fmt $v5) + " Mbps   " + [string]$abertas + " cx") -ForegroundColor Cyan >>"%PSRV%"
echo $b5 = $tot >>"%PSRV%"
echo $t5 = $seg >>"%PSRV%"
echo if (-not (Vivo)) { break } >>"%PSRV%"
echo } >>"%PSRV%"
echo if (($seg - $t30) -ge 30) { >>"%PSRV%"
echo $v30 = ($tot - $b30) * 8.0 / 1000000.0 / ($seg - $t30) >>"%PSRV%"
echo Anota ((Hora) + "DOWNLOAD  ultimos 30s: " + (Fmt $v30) + " Mbps   media do ciclo: " + (Fmt ($tot * 8.0 / 1000000.0 / $seg)) + " Mbps") >>"%PSRV%"
echo $b30 = $tot >>"%PSRV%"
echo $t30 = $seg >>"%PSRV%"
echo } >>"%PSRV%"
echo if ($seg -ge $limiteSeg) { break } >>"%PSRV%"
echo } >>"%PSRV%"
echo } >>"%PSRV%"
echo } catch { >>"%PSRV%"
echo Anota ((Hora) + "[ERRO] falha no download: " + $_.Exception.GetBaseException().Message) >>"%PSRV%"
echo } >>"%PSRV%"
echo $segf = $sw.Elapsed.TotalSeconds >>"%PSRV%"
echo Parar $id >>"%PSRV%"
echo foreach ($s in $sts) { try { $s.Close() } catch { } } >>"%PSRV%"
echo foreach ($r in $resps) { try { $r.Dispose() } catch { } } >>"%PSRV%"
echo if ($segf -le 0) { return } >>"%PSRV%"
echo if ($tot -le 0) { return } >>"%PSRV%"
echo $med = $tot * 8.0 / 1000000.0 / $segf >>"%PSRV%"
echo Anota ((Hora) + "DOWNLOAD encerrado: media " + (Fmt $med) + " Mbps   " + (Fmt ($tot / 1000000.0)) + " MB em " + (Fmt $segf) + "s   " + [string]$nconx + " cx") >>"%PSRV%"
echo $script:segD = $script:segD + $segf >>"%PSRV%"
echo $script:bytesD = $script:bytesD + $tot >>"%PSRV%"
echo if ($script:melhorD -le 0 -or $med -gt $script:melhorD) { $script:melhorD = $med } >>"%PSRV%"
echo if ($script:piorD -le 0 -or $med -lt $script:piorD) { $script:piorD = $med } >>"%PSRV%"
echo } >>"%PSRV%"
echo function FaseUp($id, $limiteSeg, $nconx) { >>"%PSRV%"
echo $tam = 262144 >>"%PSRV%"
echo $buf = New-Object byte[] $tam >>"%PSRV%"
echo $rnd = New-Object System.Random >>"%PSRV%"
echo $rnd.NextBytes($buf) >>"%PSRV%"
echo $ref = [double]$alvoUp >>"%PSRV%"
echo if ($efeU -gt 0) { $ref = [double]$efeU } >>"%PSRV%"
echo $alvoBps = $ref * 1000000.0 / 8.0 >>"%PSRV%"
echo if ($alvoBps -le 0) { $alvoBps = 1000000.0 } >>"%PSRV%"
echo $url = $base + "/upload?test_id=" + $id >>"%PSRV%"
echo $tot = [long]0 >>"%PSRV%"
echo $b5 = [long]0 >>"%PSRV%"
echo $t5 = 0.0 >>"%PSRV%"
echo $b30 = [long]0 >>"%PSRV%"
echo $t30 = 0.0 >>"%PSRV%"
echo $sw = [System.Diagnostics.Stopwatch]::StartNew() >>"%PSRV%"
echo while ($true) { >>"%PSRV%"
echo $ruim = $false >>"%PSRV%"
echo try { >>"%PSRV%"
echo $tarefas = New-Object System.Collections.ArrayList >>"%PSRV%"
echo for ($i = 0; $i -lt $nconx; $i++) { >>"%PSRV%"
echo $bc = New-Object System.Net.Http.ByteArrayContent(,$buf) >>"%PSRV%"
echo $nada = $tarefas.Add($cli.PostAsync($url, $bc)) >>"%PSRV%"
echo } >>"%PSRV%"
echo [System.Threading.Tasks.Task]::WaitAll([System.Threading.Tasks.Task[]]$tarefas.ToArray()) >>"%PSRV%"
echo for ($i = 0; $i -lt $nconx; $i++) { >>"%PSRV%"
echo $rr = $tarefas[$i].Result >>"%PSRV%"
echo if (-not $rr.IsSuccessStatusCode) { >>"%PSRV%"
echo Anota ((Hora) + "[ERRO] o servidor recusou o upload - HTTP " + [string][int]$rr.StatusCode) >>"%PSRV%"
echo $ruim = $true >>"%PSRV%"
echo } >>"%PSRV%"
echo $nada = [string]$rr.Content.ReadAsStringAsync().Result >>"%PSRV%"
echo } >>"%PSRV%"
echo } catch { $ruim = $true >>"%PSRV%"
echo Anota ((Hora) + "[ERRO] falha no upload: " + $_.Exception.GetBaseException().Message) >>"%PSRV%"
echo } >>"%PSRV%"
echo if ($ruim) { Start-Sleep -Seconds 3; break } >>"%PSRV%"
echo $tot = $tot + ([long]$tam * $nconx) >>"%PSRV%"
echo $seg = $sw.Elapsed.TotalSeconds >>"%PSRV%"
echo if (($seg - $t5) -ge 5) { >>"%PSRV%"
echo $v5 = ($tot - $b5) * 8.0 / 1000000.0 / ($seg - $t5) >>"%PSRV%"
echo Write-Host ("  UPLOAD     " + (Fmt $v5) + " Mbps   " + [string]$nconx + " cx") -ForegroundColor Magenta >>"%PSRV%"
echo $b5 = $tot >>"%PSRV%"
echo $t5 = $seg >>"%PSRV%"
echo if (-not (Vivo)) { break } >>"%PSRV%"
echo } >>"%PSRV%"
echo if (($seg - $t30) -ge 30) { >>"%PSRV%"
echo $v30 = ($tot - $b30) * 8.0 / 1000000.0 / ($seg - $t30) >>"%PSRV%"
echo Anota ((Hora) + "UPLOAD    ultimos 30s: " + (Fmt $v30) + " Mbps   media do ciclo: " + (Fmt ($tot * 8.0 / 1000000.0 / $seg)) + " Mbps") >>"%PSRV%"
echo $b30 = $tot >>"%PSRV%"
echo $t30 = $seg >>"%PSRV%"
echo } >>"%PSRV%"
echo if ($seg -ge $limiteSeg) { break } >>"%PSRV%"
echo $esperado = $tot / $alvoBps >>"%PSRV%"
echo $espera = ($esperado - $seg) * 1000.0 >>"%PSRV%"
echo if ($espera -gt 1) { Start-Sleep -Milliseconds ([int]$espera) } >>"%PSRV%"
echo } >>"%PSRV%"
echo $segf = $sw.Elapsed.TotalSeconds >>"%PSRV%"
echo Parar $id >>"%PSRV%"
echo if ($segf -le 0) { return } >>"%PSRV%"
echo if ($tot -le 0) { return } >>"%PSRV%"
echo $med = $tot * 8.0 / 1000000.0 / $segf >>"%PSRV%"
echo Anota ((Hora) + "UPLOAD encerrado: media " + (Fmt $med) + " Mbps   " + (Fmt ($tot / 1000000.0)) + " MB em " + (Fmt $segf) + "s   " + [string]$nconx + " cx") >>"%PSRV%"
echo $script:segU = $script:segU + $segf >>"%PSRV%"
echo $script:bytesU = $script:bytesU + $tot >>"%PSRV%"
echo if ($script:melhorU -le 0 -or $med -gt $script:melhorU) { $script:melhorU = $med } >>"%PSRV%"
echo if ($script:piorU -le 0 -or $med -lt $script:piorU) { $script:piorU = $med } >>"%PSRV%"
echo } >>"%PSRV%"
echo $titulo = "LAUDO_SERVIDOR" >>"%PSRV%"
echo if ($dirCfg -eq "download") { $titulo = "LAUDO_SERVIDOR - DOWNLOAD" } >>"%PSRV%"
echo if ($dirCfg -eq "upload") { $titulo = "LAUDO_SERVIDOR - UPLOAD" } >>"%PSRV%"
echo try { $host.UI.RawUI.WindowTitle = $titulo } catch { } >>"%PSRV%"
echo Anota "=====================================================" >>"%PSRV%"
echo Anota "  ABA 9 - VELOCIDADE NO SERVIDOR PROPRIO" >>"%PSRV%"
echo Anota "=====================================================" >>"%PSRV%"
echo Anota ("  Servidor : " + $base) >>"%PSRV%"
echo Anota ("  Usuario  : " + [string]$usuario) >>"%PSRV%"
echo Anota ("  Pedido   : download " + [string]$alvo + " Mbps    upload " + [string]$alvoUp + " Mbps") >>"%PSRV%"
echo Anota ("  Conexoes : download " + [string]$conxD + "    upload " + [string]$conxU) >>"%PSRV%"
echo Anota ("  Direcao  : " + $dirCfg) >>"%PSRV%"
echo if ($dirCfg -eq "ambos") { Anota ("  Alterna a cada " + [string]$bloco + "s") } >>"%PSRV%"
echo Anota ("  Inicio   : " + (Get-Date).ToString("dd/MM/yyyy HH:mm:ss")) >>"%PSRV%"
echo Anota "  Roda sem parar ate o tempo do laudo acabar." >>"%PSRV%"
echo Anota "-----------------------------------------------------" >>"%PSRV%"
echo if (-not (Entrar)) { >>"%PSRV%"
echo Anota "  [ERRO] nao consegui logar no servidor agora." >>"%PSRV%"
echo Anota "  Confira se o servidor.py continua ligado e se a rede chega nele." >>"%PSRV%"
echo Start-Sleep -Seconds 15 >>"%PSRV%"
echo exit >>"%PSRV%"
echo } >>"%PSRV%"
echo $dir = "download" >>"%PSRV%"
echo if ($dirCfg -eq "upload") { $dir = "upload" } >>"%PSRV%"
echo $limite = 999999 >>"%PSRV%"
echo if ($dirCfg -eq "ambos") { $limite = $bloco } >>"%PSRV%"
echo while (Vivo) { >>"%PSRV%"
echo $id = Comecar $dir >>"%PSRV%"
echo if ($id -eq "") { >>"%PSRV%"
echo Anota ((Hora) + "[AVISO] o servidor nao aceitou iniciar o teste de " + $dir + ". Nova tentativa em 5s.") >>"%PSRV%"
echo Start-Sleep -Seconds 5 >>"%PSRV%"
echo $nada = Entrar >>"%PSRV%"
echo if ($dirCfg -eq "ambos") { if ($dir -eq "download") { $dir = "upload" } else { $dir = "download" } } >>"%PSRV%"
echo continue >>"%PSRV%"
echo } >>"%PSRV%"
echo if ($dir -eq "download") { FaseDown $id $limite $conxD } else { FaseUp $id $limite $conxU } >>"%PSRV%"
echo Parar $id >>"%PSRV%"
echo if ($dirCfg -eq "ambos") { if ($dir -eq "download") { $dir = "upload" } else { $dir = "download" } } >>"%PSRV%"
echo } >>"%PSRV%"
echo Anota "-----------------------------------------------------" >>"%PSRV%"
echo Anota ("  Fim      : " + (Get-Date).ToString("dd/MM/yyyy HH:mm:ss")) >>"%PSRV%"
echo if ($segD -gt 0) { Anota ("  DOWNLOAD media geral: " + (Fmt ($bytesD * 8.0 / 1000000.0 / $segD)) + " Mbps   melhor: " + (Fmt $melhorD) + " Mbps   pior: " + (Fmt $piorD) + " Mbps   total: " + (Fmt ($bytesD / 1000000.0)) + " MB") } >>"%PSRV%"
echo if ($segU -gt 0) { Anota ("  UPLOAD   media geral: " + (Fmt ($bytesU * 8.0 / 1000000.0 / $segU)) + " Mbps   melhor: " + (Fmt $melhorU) + " Mbps   pior: " + (Fmt $piorU) + " Mbps   total: " + (Fmt ($bytesU / 1000000.0)) + " MB") } >>"%PSRV%"
echo if ($segD -le 0 -and $segU -le 0) { Anota "  [AVISO] nenhuma medicao valida foi concluida." } >>"%PSRV%"
echo Anota "=====================================================" >>"%PSRV%"
echo Write-Host "  Pode fechar esta janela." -ForegroundColor Yellow >>"%PSRV%"
echo } finally { Unregister-LaudoWorker } >>"%PSRV%"
echo exit 0 >>"%PSRV%"
:: --- COMO ABRIR: alternado = 1 janela / juntos = 2 janelas ---
set "SRV_LOG1=%LAUDO%\servidor_speed.txt"
set "SRV_LOG2=%LAUDO%\servidor_speed_up.txt"
if /i not "%SRV_DIRECAO%"=="ambos" goto ABA9_UMA_JANELA
if /i not "%SRV_MODO%"=="juntos" goto ABA9_UMA_JANELA
:: modo JUNTOS: duas janelas, uma so baixando e outra so enviando,
:: ao mesmo tempo. Logs separados porque sao dois processos gravando.
start "LAUDO_SRV_DL" cmd /d /c color 03 ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PSRV%" "%SRV_URL%" "%SRV_LOGIN%" "%SRV_SENHA%" "%SRV_MBPS%" "%SRV_MBPS_UP%" "download" "%SRV_LOG1%" "%SRV_CONEX_DL%" "%SRV_CONEX_UP%" "%SRV_BLOCO%" ^& exit 0
timeout /t 2 >nul
start "LAUDO_SRV_UP" cmd /d /c color 0D ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PSRV%" "%SRV_URL%" "%SRV_LOGIN%" "%SRV_SENHA%" "%SRV_MBPS%" "%SRV_MBPS_UP%" "upload" "%SRV_LOG2%" "%SRV_CONEX_DL%" "%SRV_CONEX_UP%" "%SRV_BLOCO%" ^& exit 0
goto ABA9_SEM_JANELA

:ABA9_UMA_JANELA
start "LAUDO_SERVIDOR" cmd /d /c color 03 ^& powershell -NoProfile -ExecutionPolicy Bypass -File "%PSRV%" "%SRV_URL%" "%SRV_LOGIN%" "%SRV_SENHA%" "%SRV_MBPS%" "%SRV_MBPS_UP%" "%SRV_DIRECAO%" "%SRV_LOG1%" "%SRV_CONEX_DL%" "%SRV_CONEX_UP%" "%SRV_BLOCO%" ^& exit 0
:ABA9_SEM_JANELA

:: ESPERA - F ou Ctrl+C durante a contagem finalizam a coleta.
powershell -NoProfile -ExecutionPolicy Bypass -File "%PWAIT%" %QTD_PING% "%GW%" "%ALVO_INTERNET%" "%MINUTOS%" "%TECNICO%" "%CONEXAO%" "%CTL%"

:: =========================================================
:: FINALIZAR
:: =========================================================
:FINALIZAR
cls
echo Encerrando testes e gerando laudo tecnico...
echo Se aparecer Selecionar no titulo do CMD, pressione ESC para continuar.
rem ---- duracao REAL do teste (le o que o contador PWAIT gravou) ----
rem   se o tecnico apertar F e encerrar antes, o laudo mostra o tempo
rem   que REALMENTE rodou, e nao o tempo pedido la no inicio.
set "DUR_REAL=nao registrada"
set "SEG_REAIS="
if exist "%CTL%\tempo_seg.txt" set /p "SEG_REAIS=" <"%CTL%\tempo_seg.txt"
set "RESTO_SEG=!SEG_REAIS!"
for %%D in (0 1 2 3 4 5 6 7 8 9) do if defined RESTO_SEG set "RESTO_SEG=!RESTO_SEG:%%D=!"
if defined RESTO_SEG set "SEG_REAIS="
if "!SEG_REAIS:~0,1!"=="0" if not "!SEG_REAIS!"=="0" set "SEG_REAIS="
if defined SEG_REAIS if "!SEG_REAIS:~9!"=="" (
  set /a "MIN_REAIS=SEG_REAIS/60, SEG_RESTO=SEG_REAIS-(MIN_REAIS*60)"
  set "DUR_REAL=!MIN_REAIS! min !SEG_RESTO! s"
)
del "%CTL%\tempo_seg.txt" >nul 2>&1
echo Encerrando testes e aguardando a gravacao dos logs...
set "PFIM=%TEMP%\lr_finalizar_%STAMP%_%RANDOM%.ps1"
del "%PFIM%" >nul 2>&1
echo param($controlScript,$folder) >>"%PFIM%"
echo . $controlScript >>"%PFIM%"
echo if (Stop-LaudoWorkers $folder 8) { exit 0 } else { exit 1 } >>"%PFIM%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PFIM%" "%PCTRL%" "%CTL%"
if errorlevel 1 (
  echo [ERRO] Ainda ha um processo de teste ativo. Laudo nao sera gerado com logs em gravacao.
  echo Pasta dos registros: %LAUDO%
  pause
  exit /b 1
)
echo Preparando o resumo de velocidade...
set "PQE=%TEMP%\lr_console_%STAMP%_%RANDOM%_%RANDOM%.ps1"
echo param([switch]$Restore) >>"%PQE%"
echo $ErrorActionPreference='Stop' >>"%PQE%"
echo try { >>"%PQE%"
echo     if ([Console]::IsInputRedirected -or $env:WT_SESSION) { return } >>"%PQE%"
echo     $decl='[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern System.IntPtr GetStdHandle(int n);' >>"%PQE%"
echo     $decl+='[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern bool GetConsoleMode(System.IntPtr h, out int mode);' >>"%PQE%"
echo     $decl+='[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern bool SetConsoleMode(System.IntPtr h, int mode);' >>"%PQE%"
echo     Add-Type -Name LocalInput -Namespace Laudo -MemberDefinition $decl >>"%PQE%"
echo     $handle=[Laudo.LocalInput]::GetStdHandle(-10) >>"%PQE%"
echo     $mode=0 >>"%PQE%"
echo     if (-not [Laudo.LocalInput]::GetConsoleMode($handle,[ref]$mode)) { return } >>"%PQE%"
echo     $flag=$PSCommandPath+'.ativo' >>"%PQE%"
echo     if ($Restore) { >>"%PQE%"
echo         if ([IO.File]::Exists($flag)) { >>"%PQE%"
echo             [void][Laudo.LocalInput]::SetConsoleMode($handle,($mode -bor 128 -bor 64)) >>"%PQE%"
echo             [IO.File]::Delete($flag) >>"%PQE%"
echo         } >>"%PQE%"
echo     } elseif ($mode -band 64) { >>"%PQE%"
echo         [IO.File]::WriteAllText($flag,'1') >>"%PQE%"
echo         if (-not [Laudo.LocalInput]::SetConsoleMode($handle,(($mode -bor 128) -band (-bnot 64)))) { [IO.File]::Delete($flag) } >>"%PQE%"
echo     } >>"%PQE%"
echo } catch { return } >>"%PQE%"
if not defined WT_SESSION powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PQE%" >nul 2>&1
set "PMET=%TEMP%\lr_metricas_%STAMP%_%RANDOM%.ps1"
del "%PMET%" >nul 2>&1
echo param([string]$Pasta) >>"%PMET%"
echo $ErrorActionPreference='Stop' >>"%PMET%"
echo $ci=[Globalization.CultureInfo]::InvariantCulture >>"%PMET%"
echo function Number([string]$v){[double]::Parse($v.Replace(',','.'),$ci)} >>"%PMET%"
echo function Rate($m) { >>"%PMET%"
echo     if(-not $m.Success){return $null} >>"%PMET%"
echo     $value=Number $m.Groups[1].Value >>"%PMET%"
echo     switch -Regex ($m.Groups[2].Value) { >>"%PMET%"
echo         '^^(?i)K' {$value=$value/1000;break} >>"%PMET%"
echo         '^^(?i)G' {$value=$value*1000;break} >>"%PMET%"
echo         '^^(?i)T' {$value=$value*1000000;break} >>"%PMET%"
echo         '^^(?i)M' {break} >>"%PMET%"
echo         default {$value=$value/1000000} >>"%PMET%"
echo     } >>"%PMET%"
echo     return [math]::Round($value,3) >>"%PMET%"
echo } >>"%PMET%"
echo function Format-Short($v,[switch]$Loss) { >>"%PMET%"
echo     if ($null -eq $v -or [string]$v -eq '-') { return '-' } >>"%PMET%"
echo     $value=[double]$v >>"%PMET%"
echo     if ($value -lt 0) { return '-' } >>"%PMET%"
echo     $br=[Globalization.CultureInfo]::GetCultureInfo('pt-BR') >>"%PMET%"
echo     $short=$value.ToString('0.##',$br) >>"%PMET%"
echo     if ($value -gt 0 -and $value -lt 0.01) { return '^<0,01' } >>"%PMET%"
echo     if ($Loss) { >>"%PMET%"
echo         foreach ($limit in 0.5,1.0,2.5,5.0,10.0) { >>"%PMET%"
echo             if ($value -gt $limit -and $short -eq $limit.ToString('0.##',$br)) { return ('^>'+$short) } >>"%PMET%"
echo         } >>"%PMET%"
echo         if ($value -lt 100 -and $short -eq '100') { return '^<100' } >>"%PMET%"
echo     } >>"%PMET%"
echo     return $short >>"%PMET%"
echo } >>"%PMET%"
echo function Display($v,[string]$unit){ >>"%PMET%"
echo     if($null -eq $v){return 'nao medido'} >>"%PMET%"
echo     if($unit -eq '%%'){return ((Format-Short $v -Loss)+'%%')} >>"%PMET%"
echo     return ((Format-Short $v)+' '+$unit) >>"%PMET%"
echo } >>"%PMET%"
echo $rows=New-Object Collections.ArrayList >>"%PMET%"
echo $summary=New-Object Collections.ArrayList >>"%PMET%"
echo [void]$summary.Add('VELOCIDADE - RESULTADOS GRAVADOS') >>"%PMET%"
echo $sources = ,@('OOKLA','speedlog.txt','SPEEDTEST',$env:SPEED_MOTIVO) >>"%PMET%"
echo if ($env:FAST_ATIVAR -eq 'sim' -or (Test-Path -LiteralPath (Join-Path $Pasta 'fastlog.txt'))) { >>"%PMET%"
echo     $sources += ,@('FAST','fastlog.txt','FAST',$env:FAST_MOTIVO) >>"%PMET%"
echo } >>"%PMET%"
echo foreach($source in $sources){ >>"%PMET%"
echo     $path=Join-Path $Pasta $source[1] >>"%PMET%"
echo     if(-not (Test-Path -LiteralPath $path)){ >>"%PMET%"
echo         $reason = if ($source[3]) { $source[3] } else { 'sem log de execucao' } >>"%PMET%"
echo         [void]$summary.Add($source[0]+': '+$reason+'; velocidade nao medida.') >>"%PMET%"
echo         continue >>"%PMET%"
echo     } >>"%PMET%"
echo     $text=Get-Content -LiteralPath $path -Raw -Encoding UTF8 >>"%PMET%"
echo     if([string]::IsNullOrWhiteSpace($text)){ >>"%PMET%"
echo         [void]$summary.Add($source[0]+': nenhuma rodada iniciada; velocidade nao medida.') >>"%PMET%"
echo         continue >>"%PMET%"
echo     } >>"%PMET%"
echo     $text=[regex]::Replace([string]$text,[string][char]27+'\[[0-9;?]*[A-Za-z]','') >>"%PMET%"
echo     $blocks=@([regex]::Split($text,'(?m)^^(?='+$source[2]+' EM )')^|Where-Object {$_ -match ('(?m)^^'+$source[2]+' EM ')}) >>"%PMET%"
echo     if($blocks.Count -eq 0){$blocks=@($text)} >>"%PMET%"
echo     $round=0 >>"%PMET%"
echo     foreach($block in $blocks){ >>"%PMET%"
echo         $round++ >>"%PMET%"
echo         $dl=[regex]::Match($block,'(?im)^^\s*Download\s*:\s*([0-9]+(?:[.,][0-9]+)?)\s*([KMGT]?(?:bps^|bit/s))') >>"%PMET%"
echo         if($source[0] -eq 'FAST' -and -not $dl.Success){ >>"%PMET%"
echo             $dl=[regex]::Match($block,'(?im)^^[ \t]*(?:-^>[ \t]*)?([0-9]+(?:[.,][0-9]+)?)[ \t]*([KMGT]?bps)[ \t]*\r?$') >>"%PMET%"
echo         } >>"%PMET%"
echo         $ul=[regex]::Match($block,'(?im)^^\s*Upload\s*:\s*([0-9]+(?:[.,][0-9]+)?)\s*([KMGT]?(?:bps^|bit/s))') >>"%PMET%"
echo         $download=Rate $dl;$upload=Rate $ul >>"%PMET%"
echo         $idle=$null;$jitter=$null;$loss=$null;$dlLatency=$null;$ulLatency=$null >>"%PMET%"
echo         $m=[regex]::Match($block,'(?im)^^\s*(?:Idle Latency^|Latency^|Ping)\s*:\s*([0-9]+(?:[.,][0-9]+)?)\s*ms(?:\s*\(jitter:\s*([0-9]+(?:[.,][0-9]+)?)ms)?') >>"%PMET%"
echo         if($m.Success){$idle=Number $m.Groups[1].Value;if($m.Groups[2].Success){$jitter=Number $m.Groups[2].Value}} >>"%PMET%"
echo         $m=[regex]::Match($block,'(?im)^^\s*Packet Loss:\s*([0-9]+(?:[.,][0-9]+)?)\s*%%') >>"%PMET%"
echo         if($m.Success){$loss=Number $m.Groups[1].Value} >>"%PMET%"
echo         $inverted=($dl.Success -and $ul.Success -and $ul.Index -lt $dl.Index) >>"%PMET%"
echo         if($dl.Success -and -not $inverted){ >>"%PMET%"
echo             $end=if($ul.Success){$ul.Index}else{$block.Length} >>"%PMET%"
echo             $m=[regex]::Match($block.Substring($dl.Index+$dl.Length,$end-($dl.Index+$dl.Length)),'(?m)^^\s*([0-9]+(?:[.,][0-9]+)?)\s*ms\s*\(jitter:') >>"%PMET%"
echo             if($m.Success){$dlLatency=Number $m.Groups[1].Value} >>"%PMET%"
echo         } >>"%PMET%"
echo         if($ul.Success -and -not $inverted){ >>"%PMET%"
echo             $m=[regex]::Match($block.Substring($ul.Index+$ul.Length),'(?m)^^\s*([0-9]+(?:[.,][0-9]+)?)\s*ms\s*\(jitter:') >>"%PMET%"
echo             if($m.Success){$ulLatency=Number $m.Groups[1].Value} >>"%PMET%"
echo         } >>"%PMET%"
echo         $url=[regex]::Match($block,'(?im)^^\s*Result URL:\s*(https://\S+)').Groups[1].Value >>"%PMET%"
echo         $status='SEM METRICAS RECONHECIDAS' >>"%PMET%"
echo         $complete=($null -ne $download -and $null -ne $upload) >>"%PMET%"
echo         if($source[0] -eq 'FAST'){$complete=($null -ne $download)} >>"%PMET%"
echo         if($block -match '\[RODADA INTERROMPIDA\]'){$status='PARCIAL - INTERROMPIDA'} >>"%PMET%"
echo         elseif($block -match '\[RODADA COM ERRO'){$status='ERRO'} >>"%PMET%"
echo         elseif($inverted){$status='PARCIAL - ORDEM DE METRICAS INVALIDA'} >>"%PMET%"
echo         elseif($complete -and ($url -or $block -match '\[RODADA CONCLUIDA codigo=0\]')){$status='CONCLUIDA'} >>"%PMET%"
echo         elseif($null -ne $download -or $null -ne $upload){$status='PARCIAL - SEM CONFIRMACAO DE CONCLUSAO'} >>"%PMET%"
echo         $row=[pscustomobject]@{fonte=$source[0];rodada=$round;status=$status;download_mbps=$download;upload_mbps=$upload;latencia_ociosa_ms=$idle;jitter_ocioso_ms=$jitter;latencia_download_ms=$dlLatency;latencia_upload_ms=$ulLatency;perda_percentual=$loss;url=$url} >>"%PMET%"
echo         [void]$rows.Add($row) >>"%PMET%"
echo         [void]$summary.Add(('{0} rodada {1}: {2}; download {3}; upload {4}; latencia ociosa {5}; sob download {6}; sob upload {7}; perda {8}.' -f $row.fonte,$round,$status,(Display $download 'Mbps'),(Display $upload 'Mbps'),(Display $idle 'ms'),(Display $dlLatency 'ms'),(Display $ulLatency 'ms'),(Display $loss '%%'))) >>"%PMET%"
echo     } >>"%PMET%"
echo } >>"%PMET%"
echo foreach($row in $rows){foreach($property in $row.PSObject.Properties){if($property.Value -is [double]){$property.Value=$property.Value.ToString('0.###',$ci)}}} >>"%PMET%"
echo if($rows.Count -gt 0){$rows^|Export-Csv -LiteralPath (Join-Path $Pasta 'VELOCIDADE.csv') -NoTypeInformation -Delimiter ';' -Encoding UTF8} >>"%PMET%"
echo else{Set-Content -LiteralPath (Join-Path $Pasta 'VELOCIDADE.csv') -Value 'fonte;rodada;status;download_mbps;upload_mbps;latencia_ociosa_ms;jitter_ocioso_ms;latencia_download_ms;latencia_upload_ms;perda_percentual;url' -Encoding UTF8} >>"%PMET%"
echo [void]$summary.Add('Valores ausentes sao NAO MEDIDOS, nao zero. Rodadas parciais nao certificam download/upload completos. Logs brutos preservados.') >>"%PMET%"
echo Set-Content -LiteralPath (Join-Path $Pasta 'VELOCIDADE_RESUMO.txt') -Value $summary -Encoding UTF8 >>"%PMET%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PMET%" "%LAUDO%"
if errorlevel 1 (
  echo [ERRO] Falha ao extrair metricas de velocidade. Logs brutos preservados em %LAUDO%
  if defined PQE if exist "%PQE%.ativo" powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PQE%" -Restore >nul 2>&1
  if defined PQE if exist "%PQE%" del /q "%PQE%" >nul 2>&1
  pause
  exit /b 1
)

echo Gerando o laudo...
:: =========================================================
:: LAUDO TECNICO + VOZ + TEXTO DO TELEGRAM (falar_status.ps1)
:: =========================================================
:: LAUDO TECNICO + VOZ + TELEGRAM (falar_status.ps1)  [v%VER%]
::   - evidencia por PADRAO (rajada / alternancia) com
::     contexto de amostra e quantidade de eventos
::   - CONSENSO entre multiplos destinos
::   - INDICE DE CONFIANCA do diagnostico
::   - gateway continua sendo a referencia maxima
:: =========================================================
set "PFALA=%TEMP%\falar_status_%STAMP%_%RANDOM%.ps1"
del "%PFALA%" >nul 2>&1
echo param($pasta, $modo, $ipv6Conta, $temIpv6, $mins, $tec, $cli, $conx, $aRot, $aInt, $aSrv, $aIp6, $aExt, $aExt6, $lRot, $lInt, $lSrv, $lIp6, $lExt, $lExt6, $os, $satur, $gwTxt, $macRot) >>"%PFALA%"
echo $ci = [System.Globalization.CultureInfo]::InvariantCulture >>"%PFALA%"
echo function Format-Short($v,[switch]$Loss) { >>"%PFALA%"
echo     if ($null -eq $v -or [string]$v -eq '-') { return '-' } >>"%PFALA%"
echo     $value=[double]$v >>"%PFALA%"
echo     if ($value -lt 0) { return '-' } >>"%PFALA%"
echo     $br=[Globalization.CultureInfo]::GetCultureInfo('pt-BR') >>"%PFALA%"
echo     $short=$value.ToString('0.##',$br) >>"%PFALA%"
echo     if ($value -gt 0 -and $value -lt 0.01) { return '^<0,01' } >>"%PFALA%"
echo     if ($Loss) { >>"%PFALA%"
echo         foreach ($limit in 0.5,1.0,2.5,5.0,10.0) { >>"%PFALA%"
echo             if ($value -gt $limit -and $short -eq $limit.ToString('0.##',$br)) { return ('^>'+$short) } >>"%PFALA%"
echo         } >>"%PFALA%"
echo         if ($value -lt 100 -and $short -eq '100') { return '^<100' } >>"%PFALA%"
echo     } >>"%PFALA%"
echo     return $short >>"%PFALA%"
echo } >>"%PFALA%"
echo $ESC = @("EXCELENTE","BOM","ACEITAVEL","RUIM","REPROVADO","PROBLEMA DETECTADO","PROBLEMA GRAVE") >>"%PFALA%"
echo function NotaMed($v) { if ($v -lt 0) { return -1 }; if ($v -le 50) { return 0 }; if ($v -le 100) { return 1 }; if ($v -le 150) { return 2 }; if ($v -le 200) { return 3 }; return 4 } >>"%PFALA%"
echo function NotaMax($v) { if ($v -lt 0) { return -1 }; if ($v -le 150) { return 0 }; if ($v -le 300) { return 1 }; if ($v -le 600) { return 2 }; if ($v -le 1000) { return 3 }; return 4 } >>"%PFALA%"
echo function NotaJit($v) { if ($v -lt 0) { return -1 }; if ($v -le 5) { return 0 }; if ($v -le 10) { return 1 }; if ($v -le 20) { return 2 }; if ($v -le 50) { return 3 }; return 4 } >>"%PFALA%"
echo $perfilNome='GLOBAL - todos os aparelhos' >>"%PFALA%"
echo $aparelho=([string]$env:APARELHO).Trim() >>"%PFALA%"
echo $perfilNota='A escala classifica a perda ICMP observada. Para atribuir a perda a um aparelho, compare os destinos e confirme em outro teste.' >>"%PFALA%"
echo $perfilTabela='Perda ICMP: 0%% EXCELENTE; ^>0 ate 0,5%% BOM; ^>0,5 ate 1%% ACEITAVEL; ^>1 ate 2,5%% RUIM; ^>2,5 ate 5%% REPROVADO; ^>5 ate 10%% PROBLEMA DETECTADO; ^>10%% PROBLEMA GRAVE.' >>"%PFALA%"
echo function NotaPer($p) { >>"%PFALA%"
echo     if ($p -le 0) { return 0 } >>"%PFALA%"
echo     if ($p -le 0.5) { return 1 } >>"%PFALA%"
echo     if ($p -le 1) { return 2 } >>"%PFALA%"
echo     if ($p -le 2.5) { return 3 } >>"%PFALA%"
echo     if ($p -le 5) { return 4 } >>"%PFALA%"
echo     if ($p -le 10) { return 5 } >>"%PFALA%"
echo     return 6 >>"%PFALA%"
echo } >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta 'PERFIL_PERDA.txt') -Value @($perfilNome,$perfilTabela,$perfilNota) -Encoding UTF8 >>"%PFALA%"
echo $alvos = @("ping_modem.txt","ping_internet.txt","ping_servidor.txt","ping_ipv6.txt","ping_extra.txt","ping_extra6.txt") >>"%PFALA%"
echo $nomes = @("roteador","internet","servidor","IPv6","extra IPv4","extra IPv6") >>"%PFALA%"
echo $ends  = @($aRot, $aInt, $aSrv, $aIp6, $aExt, $aExt6) >>"%PFALA%"
echo $limites = @([int]$lRot, [int]$lInt, [int]$lSrv, [int]$lIp6, [int]$lExt, [int]$lExt6) >>"%PFALA%"
echo for ($j = 0; $j -lt 6; $j = $j + 1) { if ($limites[$j] -le 0) { $limites[$j] = 120 }; if (-not $ends[$j]) { $ends[$j] = "-" } } >>"%PFALA%"
echo $toA = @(0,0,0,0,0,0); $envA = @(0,0,0,0,0,0); $respA = @(0,0,0,0,0,0); $hiA = @(0,0,0,0,0,0) >>"%PFALA%"
echo $toTA = @(0,0,0,0,0,0); $envTA = @(0,0,0,0,0,0); $pctA = @(0,0,0,0,0,0) >>"%PFALA%"
echo $rajGA = @(0,0,0,0,0,0); $rajMaxA = @(0,0,0,0,0,0); $altA = @(0,0,0,0,0,0) >>"%PFALA%"
echo $dnsA = @(0,0,0,0,0,0); $envioA = @(0,0,0,0,0,0) >>"%PFALA%"
echo $periodosAlvo = New-Object 'object[]' 6 >>"%PFALA%"
echo $pminA = @(-1,-1,-1,-1,-1,-1); $pmedA = @(-1,-1,-1,-1,-1,-1); $pmaxA = @(-1,-1,-1,-1,-1,-1); $jitA = @(-1,-1,-1,-1,-1,-1) >>"%PFALA%"
echo $pmedianA = @(-1,-1,-1,-1,-1,-1) >>"%PFALA%"
echo $evA = @(0,0,0,0,0,0); $clsA = @("","","","","",""); $pesoA = @("-","-","-","-","-","-") >>"%PFALA%"
echo $semIpv6 = $false >>"%PFALA%"
echo function Get-LaudoPingSample([string]$line) { >>"%PFALA%"
echo     if ($line -match '(?i)(encontrar o host^|find host^|unknown host^|could not resolve)') { >>"%PFALA%"
echo         return [pscustomobject]@{Kind='DnsError'; Rtt=$null} >>"%PFALA%"
echo     } >>"%PFALA%"
echo     if ($line -match '(?i)(falha ger^|general fail^|transmit fail^|falha na transmiss)') { >>"%PFALA%"
echo         return [pscustomobject]@{Kind='SendError'; Rtt=$null} >>"%PFALA%"
echo     } >>"%PFALA%"
echo     if ($line -match '(?i)(esgotad^|timed out^|inacess^|unreachable^|TTL expir(?:ed^|ad[oa])^|tempo de vida excedido)') { >>"%PFALA%"
echo         return [pscustomobject]@{Kind='NoReply'; Rtt=$null} >>"%PFALA%"
echo     } >>"%PFALA%"
echo     if ($line -match '(?i)\b(?:time^|tempo^|tiempo^|temps^|zeit^|tijd^|czas^|timp)\s*([=^<])\s*([0-9]+)\s*ms\b') { >>"%PFALA%"
echo         return [pscustomobject]@{Kind='Reply'; Rtt=[int]$Matches[2]; BelowMs=($Matches[1] -eq '^<' -and $Matches[2] -eq '1')} >>"%PFALA%"
echo     } >>"%PFALA%"
echo } >>"%PFALA%"
echo function New-LaudoPingPeriod { >>"%PFALA%"
echo     return @{ >>"%PFALA%"
echo         N=0; R=0; P=0; Seq=0; Raj=0; Rajadas=0; Alternadas=0; UltimaPerda=0 >>"%PFALA%"
echo         BelowMs=0; Envio=0; Dns=0; Picos=0; Variacao=0.0; ParesRtt=0; RttAnterior=$null >>"%PFALA%"
echo         Lat=[System.Collections.Generic.List[int]]::new() >>"%PFALA%"
echo     } >>"%PFALA%"
echo } >>"%PFALA%"
echo function Reset-LaudoPingSequence($period) { >>"%PFALA%"
echo     $period.Seq = 0 >>"%PFALA%"
echo     $period.UltimaPerda = 0 >>"%PFALA%"
echo     $period.RttAnterior = $null >>"%PFALA%"
echo } >>"%PFALA%"
echo function Measure-LaudoPingPeriods([string]$path,[int]$limite) { >>"%PFALA%"
echo     $periods = @((New-LaudoPingPeriod),(New-LaudoPingPeriod)) >>"%PFALA%"
echo     $previousPeriod = -1 >>"%PFALA%"
echo     if (Test-Path -LiteralPath $path) { >>"%PFALA%"
echo         foreach ($line in (Get-Content -LiteralPath $path)) { >>"%PFALA%"
echo             $sample = Get-LaudoPingSample $line >>"%PFALA%"
echo             if (-not $sample) { continue } >>"%PFALA%"
echo             $periodIndex = [int]$line.StartsWith('[SAT]') >>"%PFALA%"
echo             $period = $periods[$periodIndex] >>"%PFALA%"
echo             if ($periodIndex -ne $previousPeriod) { >>"%PFALA%"
echo                 Reset-LaudoPingSequence $period >>"%PFALA%"
echo                 $previousPeriod = $periodIndex >>"%PFALA%"
echo             } >>"%PFALA%"
echo             switch ($sample.Kind) { >>"%PFALA%"
echo                 'DnsError' { >>"%PFALA%"
echo                     $period.Dns++ >>"%PFALA%"
echo                     Reset-LaudoPingSequence $period >>"%PFALA%"
echo                 } >>"%PFALA%"
echo                 'SendError' { >>"%PFALA%"
echo                     $period.Envio++ >>"%PFALA%"
echo                     Reset-LaudoPingSequence $period >>"%PFALA%"
echo                 } >>"%PFALA%"
echo                 'NoReply' { >>"%PFALA%"
echo                     $period.N++ >>"%PFALA%"
echo                     $period.P++ >>"%PFALA%"
echo                     $period.Seq++ >>"%PFALA%"
echo                     $period.RttAnterior = $null >>"%PFALA%"
echo                     if ($period.Seq -eq 1 -and $period.UltimaPerda -gt 0 -and ($period.N - $period.UltimaPerda) -le 3) { >>"%PFALA%"
echo                         $period.Alternadas++ >>"%PFALA%"
echo                     } >>"%PFALA%"
echo                     if ($period.Seq -eq 2) { $period.Rajadas++ } >>"%PFALA%"
echo                     $period.Raj = [math]::Max($period.Raj,$period.Seq) >>"%PFALA%"
echo                     $period.UltimaPerda = $period.N >>"%PFALA%"
echo                 } >>"%PFALA%"
echo                 'Reply' { >>"%PFALA%"
echo                     $period.N++ >>"%PFALA%"
echo                     $period.R++ >>"%PFALA%"
echo                     $period.Seq = 0 >>"%PFALA%"
echo                     $period.Lat.Add($sample.Rtt) >>"%PFALA%"
echo                     if ($sample.BelowMs) { $period.BelowMs++ } >>"%PFALA%"
echo                     if ($sample.Rtt -ge $limite) { $period.Picos++ } >>"%PFALA%"
echo                     if ($null -ne $period.RttAnterior) { >>"%PFALA%"
echo                         $period.Variacao += [math]::Abs($sample.Rtt - $period.RttAnterior) >>"%PFALA%"
echo                         $period.ParesRtt++ >>"%PFALA%"
echo                     } >>"%PFALA%"
echo                     $period.RttAnterior = $sample.Rtt >>"%PFALA%"
echo                 } >>"%PFALA%"
echo             } >>"%PFALA%"
echo         } >>"%PFALA%"
echo     } >>"%PFALA%"
echo     return ,$periods >>"%PFALA%"
echo } >>"%PFALA%"
echo for ($i = 0; $i -lt 6; $i = $i + 1) { >>"%PFALA%"
echo $arq = Join-Path $pasta $alvos[$i] >>"%PFALA%"
echo $periods = Measure-LaudoPingPeriods $arq $limites[$i] >>"%PFALA%"
echo $periodosAlvo[$i] = $periods >>"%PFALA%"
echo $fora = $periods[0] >>"%PFALA%"
echo $sat = $periods[1] >>"%PFALA%"
echo $env = $fora.N >>"%PFALA%"
echo $to = $fora.P >>"%PFALA%"
echo $envT = $fora.N + $sat.N >>"%PFALA%"
echo $toT = $fora.P + $sat.P >>"%PFALA%"
echo $dns = $fora.Dns + $sat.Dns >>"%PFALA%"
echo $envio = $fora.Envio + $sat.Envio >>"%PFALA%"
echo $rajMax = $fora.Raj >>"%PFALA%"
echo $rajG = $fora.Rajadas >>"%PFALA%"
echo $alt = $fora.Alternadas >>"%PFALA%"
echo $pct = 0 >>"%PFALA%"
echo if ($envT -gt 0) { >>"%PFALA%"
echo     $pct = 100.0 * $toT / $envT >>"%PFALA%"
echo     $pesoA[$i] = Format-Short (100.0 / $envT) >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($fora.R -gt 0) { >>"%PFALA%"
echo     $st = $fora.Lat ^| Measure-Object -Minimum -Maximum -Average >>"%PFALA%"
echo     $pminA[$i] = [int]$st.Minimum >>"%PFALA%"
echo     $pmaxA[$i] = [int]$st.Maximum >>"%PFALA%"
echo $pmedA[$i] = [double]$st.Average >>"%PFALA%"
echo     $ord = @($fora.Lat ^| Sort-Object) >>"%PFALA%"
echo     $middle = [int][math]::Floor($ord.Count / 2) >>"%PFALA%"
echo     if ($ord.Count %% 2 -eq 1) { >>"%PFALA%"
echo         $pmedianA[$i] = $ord[$middle] >>"%PFALA%"
echo     } else { >>"%PFALA%"
echo         $pmedianA[$i] = ($ord[$middle - 1] + $ord[$middle]) / 2.0 >>"%PFALA%"
echo     } >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($fora.ParesRtt -gt 0) { $jitA[$i] = $fora.Variacao / $fora.ParesRtt } >>"%PFALA%"
echo $toTA[$i] = $toT; $envTA[$i] = $envT; $toA[$i] = $to; $envA[$i] = $env >>"%PFALA%"
echo $respA[$i] = $fora.R; $hiA[$i] = $fora.Picos; $rajGA[$i] = $rajG; $rajMaxA[$i] = $rajMax >>"%PFALA%"
echo $altA[$i] = $alt; $dnsA[$i] = $dns; $envioA[$i] = $envio; $pctA[$i] = $pct >>"%PFALA%"
echo if ($i -eq 3 -and $temIpv6 -ne "1") { $clsA[$i] = "IPV6 NAO CONFIRMADO"; $semIpv6 = $true; $evA[$i] = -1 } >>"%PFALA%"
echo elseif ($env -eq 0 -and $envT -gt 0) { $clsA[$i] = "SOMENTE SOB CARGA"; $evA[$i] = -1 } >>"%PFALA%"
echo elseif ($envT -eq 0 -and $envio -gt 0) { $clsA[$i] = 'ERRO DE ENVIO'; $evA[$i] = -1 } >>"%PFALA%"
echo elseif ($envT -eq 0 -and $dns -gt 0) { $clsA[$i] = "ERRO DE RESOLUCAO"; $evA[$i] = -1 } >>"%PFALA%"
echo elseif ($env -eq 0) { $clsA[$i] = "SEM DADOS"; $evA[$i] = -1 } >>"%PFALA%"
echo elseif ($to -eq 0) { $evA[$i] = 0 } >>"%PFALA%"
echo elseif ($rajMax -ge 3 -or ($rajMax -eq 2 -and ($env -lt 600 -or $pct -ge 1 -or $rajG -ge 2)) -or ($alt -ge 3 -and ($pct -ge 2 -or $alt -ge 6))) { $evA[$i] = 3 } >>"%PFALA%"
echo elseif ($rajMax -eq 2 -or $alt -ge 3) { $evA[$i] = 2 } >>"%PFALA%"
echo else { $evA[$i] = 1 } >>"%PFALA%"
echo } >>"%PFALA%"
echo function Test-IncludedTarget([int]$index) { >>"%PFALA%"
echo     return ($index -notin @(3,5) -or $ipv6Conta -eq '1') >>"%PFALA%"
echo } >>"%PFALA%"
echo function Format-Metric($value) { >>"%PFALA%"
echo     if ($null -eq $value -or $value -lt 0) { return '-' } >>"%PFALA%"
echo     return ([double]$value).ToString('0.###',$ci) >>"%PFALA%"
echo } >>"%PFALA%"
echo function Format-Loss($period) { >>"%PFALA%"
echo     if (-not $period.N) { return '-' } >>"%PFALA%"
echo     return Format-Short (100.0*$period.P/$period.N) -Loss >>"%PFALA%"
echo } >>"%PFALA%"
echo function Format-Period($period) { >>"%PFALA%"
echo     if (-not $period.N) { return 'sem amostras validas' } >>"%PFALA%"
echo     $label = '{0}/{1} sem resposta ({2}%%)' -f $period.P,$period.N,(Format-Loss $period) >>"%PFALA%"
echo     if ($period.R) { >>"%PFALA%"
echo         $stats = $period.Lat ^| Measure-Object -Average -Maximum >>"%PFALA%"
echo         $label += ', RTT medio/maximo {0}/{1} ms' -f (Format-Short $stats.Average),$stats.Maximum >>"%PFALA%"
echo     } >>"%PFALA%"
echo     return $label >>"%PFALA%"
echo } >>"%PFALA%"
echo $externalEvents = 0 >>"%PFALA%"
echo for ($j=1; $j -lt $alvos.Count; $j++) { >>"%PFALA%"
echo     if ((Test-IncludedTarget $j) -and $evA[$j] -ge 2) { $externalEvents++ } >>"%PFALA%"
echo } >>"%PFALA%"
echo $consenso = $externalEvents -ge 2 >>"%PFALA%"
echo $tg = @() >>"%PFALA%"
echo $tg += "LAUDO DE REDE" >>"%PFALA%"
echo $tg += "Tecnico: " + $tec >>"%PFALA%"
echo $tg += "Cliente: " + $cli >>"%PFALA%"
echo $tg += "O.S.: " + $os >>"%PFALA%"
echo $tg += "Perfil de perda: " + $perfilNome >>"%PFALA%"
echo $tg += $perfilNota >>"%PFALA%"
echo if ($satur -eq 'S') { $tg += "OBS METODO: [SAT] marca teste de velocidade ativo. Ping medio/maximo e jitter gerais usam amostras fora de [SAT]; perda total inclui os dois periodos. Consulte SOB CARGA no ZIP. [SAT] nao descarta falha nem confirma defeito na ONU." } >>"%PFALA%"
echo if ($satur -eq 'S' -and $conx -match '2\.4') { $tg += "OBS BANDA: Wi-Fi 2.4 GHz pode sofrer disputa do meio durante o teste. A origem da piora nao foi comprovada. Comparar em 5 GHz e no cabo." } >>"%PFALA%"
echo # v1057: medidas sob carga preservadas, separadas da latencia fora de SAT. >>"%PFALA%"
echo $carga = @('COMPARACAO FORA DE SAT / SOB CARGA - TESTES DE VELOCIDADE', '[SAT] indica teste ativo, nao comprova saturacao nem a causa de uma falha.', 'Fora de SAT pode incluir outros trafegos, inclusive ABA 9.', 'Enviados abaixo sao tentativas ICMP.', '') >>"%PFALA%"
echo $csvCarga = @('alvo;periodo;enviados;respondidos;perdidos;perda_percentual;ping_min_ms;ping_medio_ms;ping_max_ms;maior_rajada;ping_p95_ms;erros_envio;erros_resolucao;variacao_media_rtt_ms;pares_rtt;respostas_menor_1ms') >>"%PFALA%"
echo $carga += 'P95: valor que cobre 95 por cento dos RTTs observados, exibido com pelo menos 20 respostas no periodo.' >>"%PFALA%"
echo $temCarga = $false >>"%PFALA%"
echo for ($k = 0; $k -lt $alvos.Count; $k = $k + 1) { >>"%PFALA%"
echo     if (-not (Test-Path -LiteralPath (Join-Path $pasta $alvos[$k]))) { continue } >>"%PFALA%"
echo     $amCarga = $periodosAlvo[$k] >>"%PFALA%"
echo     if ($amCarga[1].N -gt 0) { $temCarga = $true } >>"%PFALA%"
echo     $carga += '[' + $nomes[$k].ToUpper() + '] ' + $ends[$k] >>"%PFALA%"
echo     for ($p = 0; $p -le 1; $p = $p + 1) { >>"%PFALA%"
echo         $am = $amCarga[$p] >>"%PFALA%"
echo         $rotulo = 'FORA DE SAT'; if ($p -eq 1) { $rotulo = 'SOB CARGA [SAT]' } >>"%PFALA%"
echo         $minCarga = '-'; $medCarga = '-'; $maxCarga = '-'; $perCarga = '-' >>"%PFALA%"
echo         $mediaTexto = '-' >>"%PFALA%"
echo         $p95Carga = '-' >>"%PFALA%"
echo         $classeCarga = if ($am.Envio -gt 0) { 'ERRO DE ENVIO' } elseif ($am.Dns -gt 0) { 'ERRO DE RESOLUCAO' } else { 'SEM DADOS' } >>"%PFALA%"
echo if($am.N -gt 0){$perCargaRaw=100.0*$am.P/$am.N;$perCarga=$perCargaRaw.ToString('0.######',$ci);$classeCarga=$ESC[(NotaPer $perCargaRaw)]} >>"%PFALA%"
echo         if ($am.R -gt 0) { >>"%PFALA%"
echo             $statsCarga = $am.Lat ^| Measure-Object -Minimum -Maximum -Average >>"%PFALA%"
echo             $minCarga = [string]$statsCarga.Minimum >>"%PFALA%"
echo             $medCarga = Format-Metric $statsCarga.Average >>"%PFALA%"
echo             $mediaTexto = Format-Short $statsCarga.Average >>"%PFALA%"
echo             $maxCarga = [string]$statsCarga.Maximum >>"%PFALA%"
echo             if ($am.R -ge 20) { >>"%PFALA%"
echo                 $ordered = @($am.Lat ^| Sort-Object) >>"%PFALA%"
echo                 $p95Index = [int][math]::Ceiling(0.95*$ordered.Count) - 1 >>"%PFALA%"
echo                 $p95Carga = [string]$ordered[$p95Index] >>"%PFALA%"
echo             } >>"%PFALA%"
echo         } >>"%PFALA%"
echo         $carga += ('  {0}: enviados {1}; respondidos {2}; perdidos {3}; perda {4}%%; RTT min/medio/max {5}/{6}/{7} ms; maior rajada {8}.' -f $rotulo,$am.N,$am.R,$am.P,(Format-Loss $am),$minCarga,$mediaTexto,$maxCarga,$am.Raj) >>"%PFALA%"
echo         if ($am.N -eq 0) { $carga += '  SEM AMOSTRAS neste periodo; nao permite aprovar nem reprovar.' } >>"%PFALA%"
echo         if ($am.Envio -gt 0 -or $am.Dns -gt 0) { >>"%PFALA%"
echo             $carga += ('  Erros fora da contagem ICMP: envio {0}, resolucao {1}.' -f $am.Envio,$am.Dns) >>"%PFALA%"
echo         } >>"%PFALA%"
echo         if ($p95Carga -ne '-') { $carga += '  RTT P95: ' + $p95Carga + ' ms.' } >>"%PFALA%"
echo         $variation = '-' >>"%PFALA%"
echo         if ($am.ParesRtt) { $variation = Format-Metric ($am.Variacao / $am.ParesRtt) } >>"%PFALA%"
echo         $carga += '  Variacao media de RTT: {0} ms em {1} pares consecutivos.' -f (Format-Short $variation),$am.ParesRtt >>"%PFALA%"
echo         if ($am.BelowMs) { $carga += '  Respostas abaixo de 1 ms: ' + $am.BelowMs + '. Calculos usam 1 ms como limite superior para essas respostas.' } >>"%PFALA%"
echo         $csvCarga += (@($nomes[$k],$rotulo,$am.N,$am.R,$am.P,$perCarga,$minCarga,$medCarga,$maxCarga,$am.Raj,$p95Carga,$am.Envio,$am.Dns,$variation,$am.ParesRtt,$am.BelowMs) -join ';') >>"%PFALA%"
echo         $carga += "  Classificacao da perda ICMP: " + $classeCarga + " / perfil " + $perfilNome >>"%PFALA%"
echo     } >>"%PFALA%"
echo     if ($amCarga[0].R -ge 20 -and $amCarga[1].R -ge 20) { >>"%PFALA%"
echo         $medFora = ($amCarga[0].Lat ^| Measure-Object -Average).Average >>"%PFALA%"
echo         $medDentro = ($amCarga[1].Lat ^| Measure-Object -Average).Average >>"%PFALA%"
echo         $deltaCarga = ($medDentro - $medFora).ToString('0.##',[Globalization.CultureInfo]::GetCultureInfo('pt-BR')) >>"%PFALA%"
echo         $carga += '  Diferenca de RTT medio em SAT menos fora de SAT: ' + $deltaCarga + ' ms.' >>"%PFALA%"
echo     } elseif ($amCarga[1].N -gt 0) { >>"%PFALA%"
echo         $carga += '  Amostra curta para comparar o RTT: minimo de 20 respostas em cada periodo.' >>"%PFALA%"
echo     } >>"%PFALA%"
echo     if ($amCarga[1].P -gt 0) { $carga += '  ATENCAO: houve perda ICMP durante o teste. Preservada para investigacao; [SAT] nao torna a perda inofensiva.' } >>"%PFALA%"
echo     $carga += '' >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($satur -eq 'S' -and -not $temCarga) { $carga += 'ATENCAO: teste de velocidade habilitado, mas sem amostras [SAT] validas. Comportamento sob carga nao avaliado.' } >>"%PFALA%"
echo $carga += 'O ping mede a resposta ICMP. A qualidade de reproducao de video nao foi medida.' >>"%PFALA%"
echo $carga += 'Se houver piora sob carga, verifique a disputa por banda, as filas, o Wi-Fi e os erros do enlace.' >>"%PFALA%"
echo $carga += 'Comparar no cabo com e sem carga, separar download/upload, consultar erros/descartes, sinal optico e eventos da ONU/OLT. Em suspeita da ONU, repetir com equipamento conhecido bom mantendo as demais condicoes e verificar se a falha acompanha a troca.' >>"%PFALA%"
echo $carga += 'Ping ruim sozinho nao confirma defeito fisico na ONU.' >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta 'SOB_CARGA.txt') -Value $carga -Encoding UTF8 >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta 'SOB_CARGA.csv') -Value $csvCarga -Encoding UTF8 >>"%PFALA%"
echo $velResumo=@() >>"%PFALA%"
echo $velFile=Join-Path $pasta 'VELOCIDADE_RESUMO.txt' >>"%PFALA%"
echo if(Test-Path $velFile){$velResumo=@(Get-Content $velFile -Encoding UTF8)} >>"%PFALA%"
echo $tg += @($velResumo ^| Select-Object -First 8) >>"%PFALA%"
echo $tg += "Conexao: " + $conx + " (informada pelo tecnico)" >>"%PFALA%"
echo $tg += "Gateway: " + $gwTxt + "   MAC: " + $macRot >>"%PFALA%"
echo $tg += "PC: " + $env:COMPUTERNAME + "   Data: " + (Get-Date -Format "dd/MM/yyyy HH:mm") >>"%PFALA%"
echo $tg += "Duracao: " + $mins >>"%PFALA%"
echo $tg += "" >>"%PFALA%"
echo $rel = @() >>"%PFALA%"
echo $rel += "=========================================================" >>"%PFALA%"
echo $rel += "        LAUDO DE REDE - VEREDITO TECNICO" >>"%PFALA%"
echo $rel += "=========================================================" >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "TECNICO .........: " + $tec >>"%PFALA%"
echo $rel += "CLIENTE .........: " + $cli >>"%PFALA%"
echo $rel += "CONEXAO USADA ...: " + $conx + " (informada pelo tecnico)" >>"%PFALA%"
echo $rel += "PERFIL DE PERDA .: " + $perfilNome >>"%PFALA%"
echo $rel += $perfilNota >>"%PFALA%"
echo $rel += "DATA / HORA .....: " + (Get-Date -Format "dd/MM/yyyy HH:mm:ss") >>"%PFALA%"
echo $rel += 'METODO: perda total por destino inclui [SAT]. As estatisticas principais de RTT, picos e rajadas usam as amostras fora de [SAT].' >>"%PFALA%"
echo $rel += 'O Speedtest mede outro fluxo ate o servidor escolhido. O ping mede o tempo de ida e volta ao alvo indicado.' >>"%PFALA%"
echo if ($ipv6Conta -ne '1') { $rel += 'Os alvos IPv6 aparecem para consulta e ficam fora da nota geral.' } >>"%PFALA%"
echo if ($satur -eq 'S' -and $conx -match '2\.4') { $rel += "OBS BANDA .......: Wi-Fi 2.4 GHz pode ter disputa do meio durante o teste. Ping/perda elevados exigem comparacao em 5 GHz e no cabo, com e sem carga; nao comprovam nem excluem defeito do equipamento." } >>"%PFALA%"
echo $rel += "COMPUTADOR ......: " + $env:COMPUTERNAME >>"%PFALA%"
echo $rel += "USUARIO .........: " + $env:USERNAME >>"%PFALA%"
echo $rel += "DURACAO DO TESTE : " + $mins >>"%PFALA%"
echo if ($env:DURACAO_FORA_PADRAO -eq 'S') { $rel += ("DURACAO PLANEJADA: {0} min, confirmada pelo tecnico. Recomendado: {1} min." -f $env:MINUTOS,$env:MINUTOS_RECOMENDADOS) } >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += $carga >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += $velResumo >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "RESULTADO POR ALVO" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $totHi = 0 >>"%PFALA%"
echo $detalhe = '' >>"%PFALA%"
echo $pioresc = 0 >>"%PFALA%"
echo $worstTarget = '' >>"%PFALA%"
echo $linhasCsv = @("alvo;enviados;perdidos;perda_percentual;ping_min;ping_medio;ping_max;picos;classificacao;erros_envio;erros_resolucao;maior_rajada_fora_sat;enviados_fora_sat;perdidos_fora_sat;enviados_sat;perdidos_sat;mediana_fora_sat_ms;variacao_media_rtt_fora_sat_ms;pares_rtt_fora_sat;respostas_menor_1ms_fora_sat") >>"%PFALA%"
echo $tableRows=@() >>"%PFALA%"
echo $layout='  {0,-12} {1,7} {2,7} {3,8} {4,7} {5,6}   {6}' >>"%PFALA%"
echo $tableRows+=($layout -f 'ALVO','PERDA','MIN','MEDIA','MAX','PICOS','CLASSIFICACAO') >>"%PFALA%"
echo $tableRows+=('  '+('-'*70)) >>"%PFALA%"
echo for ($i = 0; $i -lt 6; $i = $i + 1) { >>"%PFALA%"
echo if ($i -ge 4 -and $ends[$i] -eq '-' -and $envTA[$i] -eq 0 -and $dnsA[$i] -eq 0 -and $envioA[$i] -eq 0) { continue } >>"%PFALA%"
echo $envLimpo = $envA[$i]; $to = $toTA[$i]; $env = $envTA[$i]; $resp = $respA[$i]; $hi = $hiA[$i]; $rajG = $rajGA[$i]; $rajMax = $rajMaxA[$i]; $alt = $altA[$i]; $pct = $pctA[$i]; $peso = $pesoA[$i] >>"%PFALA%"
echo $pctCsv = if ($env -gt 0) { $pct.ToString("0.######",$ci) } else { "-" } >>"%PFALA%"
echo $pctTxt = if ($env -gt 0) { Format-Short $pct -Loss } else { '-' } >>"%PFALA%"
echo $pmin = "-"; $pmed = "-"; $pmax = "-"; $jit = "-" >>"%PFALA%"
echo $outside = $periodosAlvo[$i][0] >>"%PFALA%"
echo $loaded = $periodosAlvo[$i][1] >>"%PFALA%"
echo $pmin = Format-Metric $pminA[$i] >>"%PFALA%"
echo $pmed = Format-Short $pmedA[$i] >>"%PFALA%"
echo $pmax = Format-Metric $pmaxA[$i] >>"%PFALA%"
echo $jit = Format-Short $jitA[$i] >>"%PFALA%"
echo $medianText = Format-Short $pmedianA[$i] >>"%PFALA%"
echo $obs = "" >>"%PFALA%"
echo $classe = $clsA[$i] >>"%PFALA%"
echo $notaTxt = "" >>"%PFALA%"
echo $puxou = "" >>"%PFALA%"
echo if ($evA[$i] -ge 0) { >>"%PFALA%"
echo $ev = $evA[$i] >>"%PFALA%"
echo if ($ev -eq 3) { >>"%PFALA%"
echo $nBase = NotaPer $pct >>"%PFALA%"
echo if ($rajMax -ge 3) { $nRaj = [Math]::Max($nBase,6) } else { $nRaj = [Math]::Max($nBase,5) } >>"%PFALA%"
echo $partes = @() >>"%PFALA%"
echo if ($rajMax -ge 2) { $partes += "maior rajada de " + $rajMax + " consecutivos, " + $rajG + " evento(s) de rajada" } >>"%PFALA%"
echo if ($alt -ge 3) { $partes += "padrao alternado (" + $alt + " perdas em cadencia curta)" } >>"%PFALA%"
echo $obs = ($partes -join " e ") + " em " + $env + " pacotes (" + $pctTxt + " por cento) - padrao de perda ICMP a investigar" >>"%PFALA%"
echo } >>"%PFALA%"
echo elseif ($ev -eq 2) { >>"%PFALA%"
echo $nBase = NotaPer $pct >>"%PFALA%"
echo if ($consenso) { $nRaj = [Math]::Max($nBase,5); $obs = "evento de perda (2 consecutivas ou alternancia) com perda tambem em outros destinos" } >>"%PFALA%"
echo else { >>"%PFALA%"
echo $nRaj = [Math]::Max($nBase,3) >>"%PFALA%"
echo if ($rajMax -eq 2) { $obs = "evento de 2 perdas consecutivas em " + $env + " pacotes (" + $pctTxt + " por cento) - perda contabilizada" } >>"%PFALA%"
echo else { $obs = "alternancia de perdas (" + $alt + " pares proximos) em " + $env + " pacotes (" + $pctTxt + " por cento) - perda contabilizada" } >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo elseif ($ev -eq 1) { >>"%PFALA%"
echo $nRaj = NotaPer $pct >>"%PFALA%"
echo if ($pct -le 2) { $obs = "perda de " + $to + " de " + $env + " pacotes (" + $pctTxt + " por cento), sem rajada - contabilizada na classificacao" } >>"%PFALA%"
echo elseif ($pct -le 5) { $obs = [string]$to + " perdas em " + $env + " pacotes (" + $pctTxt + " por cento), sem rajada - contabilizada na classificacao" } >>"%PFALA%"
echo else { $obs = "volume alto de perda (" + $to + " de " + $env + " pacotes, " + $pctTxt + " por cento), sem rajada continua - contabilizada integralmente" } >>"%PFALA%"
echo } >>"%PFALA%"
echo else { $nRaj = 0 } >>"%PFALA%"
echo $nMed = NotaMed $pmedA[$i] >>"%PFALA%"
echo $nMax = NotaMax ([int]$pmaxA[$i]) >>"%PFALA%"
echo $nJit = NotaJit ([double]$jitA[$i]) >>"%PFALA%"
echo $nPer = NotaPer $pct >>"%PFALA%"
echo if ($i -eq 0 -and $pct -gt 2) { >>"%PFALA%"
echo $piorFora = -1 >>"%PFALA%"
echo for ($k = 1; $k -le 5; $k = $k + 1) { if ($evA[$k] -ge 0 -and $envA[$k] -gt 0 -and $pctA[$k] -gt $piorFora) { $piorFora = $pctA[$k] } } >>"%PFALA%"
echo if ($piorFora -ge 0 -and $pct -ge (($piorFora * 3) + 2)) { >>"%PFALA%"
echo $obs = 'O gateway deixou de responder mais que os destinos externos. Pode haver limitacao de resposta ICMP; isso nao comprova perda do trafego encaminhado. Confira a perda em outros destinos e compare com um teste por cabo antes de atribuir o resultado ao aparelho.' >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($satur -eq 'S' -and $envLimpo -lt 60) { >>"%PFALA%"
echo     $obs += ' Poucas amostras fora de SAT. Confirme com uma coleta mais longa.' >>"%PFALA%"
echo } >>"%PFALA%"
echo $pior = $nRaj >>"%PFALA%"
echo $quem = "rajada/perda continua" >>"%PFALA%"
echo if ($ev -eq 1) { $quem = "perda de pacotes" } >>"%PFALA%"
echo if ($nPer -gt $pior) { $pior = $nPer; $quem = "perda de pacotes" } >>"%PFALA%"
echo if ($nMed -gt $pior) { $pior = $nMed; $quem = 'ping medio ' + $pmed + ' ms' } >>"%PFALA%"
echo $maxObs = "" >>"%PFALA%"
echo $nMaxEf = $nMax >>"%PFALA%"
echo $corrobora = (($nJit -ge 1) -or ($hi -ge 2) -or ($nMed -ge 2) -or ($to -gt 0) -or ($rajMax -ge 2)) >>"%PFALA%"
echo if ($nMax -ge 3 -and -not $corrobora) { >>"%PFALA%"
echo $nMaxEf = 2 >>"%PFALA%"
echo if ($nMaxEf -gt $pior) { $pior = $nMaxEf; $quem = "pico isolado de " + $pmaxA[$i] + " ms (nao corroborado - ver observacao)" } >>"%PFALA%"
echo $maxObs = "pico unico de " + $pmaxA[$i] + " ms sem corroboracao (jitter baixo, 1 unico pico, sem perda) - tratado como evento isolado, nao reprova o enlace" >>"%PFALA%"
echo } >>"%PFALA%"
echo else { >>"%PFALA%"
echo if ($nMax -gt $pior) { $pior = $nMax; $quem = "ping maximo " + $pmaxA[$i] + " ms" } >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($nJit -gt $pior) { $pior = $nJit; $quem = 'variacao media de RTT de ' + $jit + ' ms' } >>"%PFALA%"
echo if ($to -gt 0 -and $outside.P -eq 0) { $obs = 'Todas as perdas deste alvo ocorreram durante o teste de velocidade.' } >>"%PFALA%"
echo $classe = $ESC[$pior] >>"%PFALA%"
echo if ($pior -eq 0) { $puxou = "" } else { $puxou = " (puxado por: " + $quem + ")" } >>"%PFALA%"
echo $medLabel = if ($nMed -ge 0) { $ESC[$nMed] } else { 'N/D' } >>"%PFALA%"
echo $maxLbl = if ($nMax -ge 0) { $ESC[$nMaxEf] } else { 'N/D' } >>"%PFALA%"
echo $jitLabel = if ($nJit -ge 0) { $ESC[$nJit] } else { 'N/D' } >>"%PFALA%"
echo if ($maxObs) { $maxLbl += '* (pico isolado)' } >>"%PFALA%"
echo $notaTxt = 'perda ' + $ESC[$nPer] + ' / medio ' + $medLabel + ' / maximo ' + $maxLbl + ' / variacao ' + $jitLabel >>"%PFALA%"
echo if ($maxObs -ne "") { if ($obs -eq "") { $obs = $maxObs } else { $obs = $obs + ". " + $maxObs } } >>"%PFALA%"
echo if ($pior -ge 3 -and $obs -eq "") { $obs = "sem perda relevante, porem a latencia reprova: " + $quem } >>"%PFALA%"
echo if ($classe -like "PROBLEMA*" -and $env -gt 0 -and $env -lt 300) { $obs = $obs + ". Amostra de " + $env + " pacotes e pequena - confirmar com teste de %MINUTOS_RECOMENDADOS% minutos ou mais" } >>"%PFALA%"
echo $clsA[$i] = $classe >>"%PFALA%"
echo } >>"%PFALA%"
echo $ana = "" >>"%PFALA%"
echo if ($classe -eq "IPV6 NAO CONFIRMADO") { $ana = "A checagem inicial nao confirmou IPv6 para a coleta." } >>"%PFALA%"
echo elseif ($classe -eq "ERRO DE RESOLUCAO") { $ana = "O nome do destino nao foi resolvido para a familia testada. Confira o alvo e o DNS." } >>"%PFALA%"
echo elseif ($classe -eq 'ERRO DE ENVIO') { $ana = 'O Windows informou erro ao enviar os pings. Confira o adaptador, a conexao e a rota deste computador.' } >>"%PFALA%"
echo elseif ($classe -eq "SOMENTE SOB CARGA") { $ana = "Ha amostras em SAT, exibidas em SOB_CARGA.txt; nao ha amostras fora de SAT para julgar latencia sem o teste." } >>"%PFALA%"
echo elseif ($classe -eq 'SEM DADOS') { $ana = 'Sem registros validos de ping para este alvo.' } >>"%PFALA%"
echo else { >>"%PFALA%"
echo     $ana = 'Resultado ICMP ' + $classe + $puxou + '. ' + $obs >>"%PFALA%"
echo } >>"%PFALA%"
echo $rel += '' >>"%PFALA%"
echo $rel += "[" + $nomes[$i].ToUpper() + "]   alvo: " + $ends[$i] >>"%PFALA%"
echo $rel += "   Pacotes enviados ...: " + $env >>"%PFALA%"
echo $rel += "   Respondidos total ..: " + ($env - $to) >>"%PFALA%"
echo $rel += "   Respondidos fora SAT: " + $resp >>"%PFALA%"
echo $rel += "   Perdidos ...........: " + $to + "   (" + $pctTxt + " %%)" >>"%PFALA%"
echo if ($envioA[$i] -gt 0 -or $dnsA[$i] -gt 0) { >>"%PFALA%"
echo     $errosLinha = 'Erros fora da contagem ICMP: envio {0}, resolucao {1}.' -f $envioA[$i],$dnsA[$i] >>"%PFALA%"
echo     $rel += '   ' + $errosLinha >>"%PFALA%"
echo } >>"%PFALA%"
echo $rel += "   Peso de 1 pacote ...: " + $peso + " %% da amostra" >>"%PFALA%"
echo $rel += '   Fora de SAT ........: ' + (Format-Period $outside) >>"%PFALA%"
echo if ($loaded.N -or $satur -eq 'S') { $rel += '   Durante SAT ........: ' + (Format-Period $loaded) } >>"%PFALA%"
echo $rel += '   RTT fora de SAT (ms): min ' + $pmin + ' / media ' + $pmed + ' / mediana ' + $medianText + ' / max ' + $pmax >>"%PFALA%"
echo $rel += '   Variacao media RTT .: ' + $jit + ' ms em ' + $outside.ParesRtt + ' pares validos fora de SAT' >>"%PFALA%"
echo if ($outside.BelowMs) { $rel += '   Abaixo de 1 ms .....: ' + $outside.BelowMs + ' respostas fora de SAT. O calculo usa 1 ms nessas respostas.' } >>"%PFALA%"
echo $rel += '   Picos a partir de ' + $limites[$i] + ' ms fora de SAT: ' + $hi >>"%PFALA%"
echo $rel += '   Rajadas fora de SAT : ' + $rajG + ' evento(s) de 2+ / maior sequencia de perdas: ' + $rajMax >>"%PFALA%"
echo $rel += '   Alternadas fora SAT : ' + $alt + ' perdas em cadencia curta' >>"%PFALA%"
echo if ($loaded.N) { >>"%PFALA%"
echo     $rel += '   Rajadas durante SAT : ' + $loaded.Rajadas + ' evento(s) de 2+ / maior sequencia de perdas: ' + $loaded.Raj >>"%PFALA%"
echo     $rel += '   Picos a partir de ' + $limites[$i] + ' ms durante SAT: ' + $loaded.Picos >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($notaTxt) { $rel += '   NOTAS ..............: ' + $notaTxt } >>"%PFALA%"
echo $rel += "   CLASSIFICACAO ......: " + $classe + $puxou >>"%PFALA%"
echo $rel += "   Analise ............: " + $ana >>"%PFALA%"
echo $linhasCsv += ($nomes[$i] + ";" + $env + ";" + $to + ";" + $pctCsv + ";" + $pmin + ";" + (Format-Metric $pmedA[$i]) + ";" + $pmax + ";" + $hi + ";" + $classe + ";" + $envioA[$i] + ";" + $dnsA[$i] + ";" + $rajMax + ";" + $outside.N + ";" + $outside.P + ";" + $loaded.N + ";" + $loaded.P + ";" + (Format-Metric $pmedianA[$i]) + ";" + (Format-Metric $jitA[$i]) + ";" + $outside.ParesRtt + ";" + $outside.BelowMs) >>"%PFALA%"
echo $displayLoss=if ($env) { $pctTxt+'%%' } else { '-' } >>"%PFALA%"
echo $displayPeaks=if ($envLimpo) { $hi } else { '-' } >>"%PFALA%"
echo $tableRows+=($layout -f $nomes[$i],$displayLoss,$pmin,$pmed,$pmax,$displayPeaks,$classe) >>"%PFALA%"
echo $tg += $nomes[$i] + " (" + $ends[$i] + ")" >>"%PFALA%"
echo $tg += '   perda total ' + $to + '/' + $env + ' (' + $pctTxt + '%%) - RTT fora SAT min/med/max ' + $pmin + '/' + $pmed + '/' + $pmax + ' ms' >>"%PFALA%"
echo if ($loaded.N) { $tg += '   SAT: ' + (Format-Period $loaded) } >>"%PFALA%"
echo $tg += "   " + $classe + $puxou >>"%PFALA%"
echo if ($envioA[$i] -gt 0 -or $dnsA[$i] -gt 0) { $tg += '   ' + $errosLinha } >>"%PFALA%"
echo $detalhe += $nomes[$i] + ': ' + $classe + '. ' >>"%PFALA%"
echo if ($env -gt 0) { $detalhe += 'Perda total de ' + $pctTxt + ' por cento. ' } >>"%PFALA%"
echo if ($resp -gt 0) { $detalhe += 'Fora do teste de velocidade, media de ' + $pmed + ' e maximo de ' + $pmax + ' milissegundos. ' } >>"%PFALA%"
echo if ($evA[$i] -ge 0 -and (Test-IncludedTarget $i)) { >>"%PFALA%"
echo     $totHi += $hi >>"%PFALA%"
echo     if ($pior -gt $pioresc) { $pioresc = $pior; $worstTarget = $nomes[$i] + $puxou } >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta 'PERDA_PACOTES.csv') -Value $linhasCsv -Encoding UTF8 >>"%PFALA%"
echo Set-Content -LiteralPath (Join-Path $pasta 'RESUMO_PING.txt') -Value $tableRows -Encoding ASCII >>"%PFALA%"
echo $semBaseInternet = ($envA[1] -eq 0) >>"%PFALA%"
echo $semPares = ($jitA[1] -lt 0) >>"%PFALA%"
echo $falhasColeta = @() >>"%PFALA%"
echo foreach ($j in 0,1) { >>"%PFALA%"
echo     if ($envA[$j] -eq 0) { $falhasColeta += ($nomes[$j] + ' sem amostras fora de SAT') } >>"%PFALA%"
echo     if ($envioA[$j] -or $dnsA[$j]) { $falhasColeta += ('{0}: {1} erro(s) de envio, {2} de resolucao' -f $nomes[$j],$envioA[$j],$dnsA[$j]) } >>"%PFALA%"
echo } >>"%PFALA%"
echo $coletaIncompleta = ($falhasColeta.Count -gt 0) >>"%PFALA%"
echo $alertas = @() >>"%PFALA%"
echo if ($coletaIncompleta) { $alertas += ('Coleta incompleta. ' + ($falhasColeta -join ', ') + '. Repita a medicao.') } >>"%PFALA%"
echo foreach ($j in 0,1) { >>"%PFALA%"
echo     $sob = $periodosAlvo[$j][1] >>"%PFALA%"
echo     if ($sob.P) { $alertas += ('Perda durante SAT no alvo {0}: {1}/{2}. Maior sequencia de perdas: {3}.' -f $nomes[$j],$sob.P,$sob.N,$sob.Raj) } >>"%PFALA%"
echo } >>"%PFALA%"
echo $resultadoGeral = $ESC[$pioresc] >>"%PFALA%"
echo if ($envTA[1] -eq 0) { $resultadoGeral = 'INCONCLUSIVO - SEM AMOSTRAS DE INTERNET' } >>"%PFALA%"
echo elseif ($semBaseInternet) { $resultadoGeral = 'INCONCLUSIVO FORA DE SAT' } >>"%PFALA%"
echo elseif ($semPares -and $pioresc -lt 3) { $resultadoGeral = 'INCONCLUSIVO - SEM PARES DE RTT NA INTERNET' } >>"%PFALA%"
echo elseif ($coletaIncompleta -and $pioresc -lt 3) { $resultadoGeral = 'INCONCLUSIVO - COLETA INCOMPLETA' } >>"%PFALA%"
echo $scoreTexto = 'NAO CALCULADO - sem pares de respostas consecutivas da internet fora de SAT' >>"%PFALA%"
echo if ($coletaIncompleta) { $scoreTexto = 'NAO CALCULADO - coleta incompleta' } >>"%PFALA%"
echo if (-not $semPares -and -not $coletaIncompleta) { >>"%PFALA%"
echo $refI = 1 >>"%PFALA%"
echo $scMed = $pmedA[1] >>"%PFALA%"
echo $scJit = $jitA[1] >>"%PFALA%"
echo $scPer = $pctA[1] >>"%PFALA%"
echo $compPer = 40 - ($scPer * 6); if ($compPer -lt 0) { $compPer = 0 } >>"%PFALA%"
echo $compLat = [math]::Max(0.0,25.0 - [math]::Max(0.0,($scMed - 50)) * 0.125) >>"%PFALA%"
echo $compJit = [math]::Max(0.0,20.0 - [math]::Max(0.0,($scJit - 20)) * 0.111) >>"%PFALA%"
echo $compRaj = 15 >>"%PFALA%"
echo if ($rajMaxA[$refI] -ge 3) { $compRaj = 0 } elseif ($rajMaxA[$refI] -eq 2) { $compRaj = 7 } elseif ($toA[$refI] -gt 0) { $compRaj = 12 } >>"%PFALA%"
echo $score = [math]::Round($compPer + $compLat + $compJit + $compRaj) >>"%PFALA%"
echo if ($score -lt 0) { $score = 0 }; if ($score -gt 100) { $score = 100 } >>"%PFALA%"
echo if ($pioresc -ge 4) { if ($score -gt 40) { $score = 40 } } elseif ($pioresc -eq 3) { if ($score -gt 60) { $score = 60 } } elseif ($pioresc -eq 2) { if ($score -gt 75) { $score = 75 } } >>"%PFALA%"
echo $cap = 100 >>"%PFALA%"
echo if ($pioresc -eq 1) { $cap = 89 } >>"%PFALA%"
echo elseif ($pioresc -eq 2) { $cap = 74 } >>"%PFALA%"
echo elseif ($pioresc -eq 3) { $cap = 59 } >>"%PFALA%"
echo elseif ($pioresc -ge 4) { $cap = 39 } >>"%PFALA%"
echo $score = [math]::Min($score,$cap) >>"%PFALA%"
echo if ($score -ge 90) { $scLbl = "EXCELENTE" } elseif ($score -ge 75) { $scLbl = "BOM" } elseif ($score -ge 60) { $scLbl = "ACEITAVEL" } elseif ($score -ge 40) { $scLbl = "RUIM" } else { $scLbl = "CRITICO" } >>"%PFALA%"
echo $scoreTexto = [string]$score + '/100 (' + $scLbl + ')' >>"%PFALA%"
echo } >>"%PFALA%"
echo $triagem = ($env:TRIAGEM_RAPIDA -eq 'S') >>"%PFALA%"
echo $shortRun = ($env:SEG_REAIS -notmatch '^^\d+$' -or [double]$env:SEG_REAIS -lt (%MINUTOS_RECOMENDADOS% * 60)) >>"%PFALA%"
echo if ($triagem -or $shortRun -or $mins -eq 'nao registrada') { >>"%PFALA%"
echo     $tag=if ($triagem) { 'TRIAGEM RAPIDA' } else { 'RESULTADO PRELIMINAR' } >>"%PFALA%"
echo     $alertas = @('Amostra curta ou duracao nao confirmada. Nao aprova o aparelho. Confirme com %MINUTOS_RECOMENDADOS% minutos.') + $alertas >>"%PFALA%"
echo     $resultadoGeral = $tag + ' - ' + $resultadoGeral >>"%PFALA%"
echo     $scoreTexto = 'NAO CALCULADO - duracao inferior a %MINUTOS_RECOMENDADOS% minutos ou nao registrada' >>"%PFALA%"
echo } >>"%PFALA%"
echo $eh24 = ($conx -match '2\.4') >>"%PFALA%"
echo $duplo = ($conx -match '(?i)^^ATENCAO') >>"%PFALA%"
echo $diagT = @('Perfil global de perda ICMP.','Compare os destinos e confirme a causa com outra coleta e com os registros do equipamento.') >>"%PFALA%"
echo $curto = 'Classificacao do teste: ' + $resultadoGeral + '. ' >>"%PFALA%"
echo if ($worstTarget -and $resultadoGeral -notlike 'INCONCLUSIVO*') { $curto += 'Alvo com essa classificacao: ' + $worstTarget + '. ' } >>"%PFALA%"
echo if ($alertas.Count) { $curto += ($alertas -join ' ') + ' ' } >>"%PFALA%"
echo $conf = 'LIMITADA PARA IDENTIFICAR A CAUSA' >>"%PFALA%"
echo $confTxt = 'as respostas ICMP dependem do destino e da rota' >>"%PFALA%"
echo $sinais = @('Compare o roteador e os destinos externos no mesmo periodo.') >>"%PFALA%"
echo $dg = @() >>"%PFALA%"
echo $dg += "[TECNICO]" >>"%PFALA%"
echo foreach ($x in $diagT) { $dg += $x } >>"%PFALA%"
echo $dg += "" >>"%PFALA%"
echo $dg += "[CONFIANCA DO DIAGNOSTICO]" >>"%PFALA%"
echo $dg += "  Nivel ..: " + $conf + " (" + $confTxt + ")" >>"%PFALA%"
echo foreach ($x in $sinais) { $dg += "  - " + $x } >>"%PFALA%"
echo $dg += "" >>"%PFALA%"
echo $dg += '[EVIDENCIA TECNICA POR DESTINO]' >>"%PFALA%"
echo $dg += '  Perda total ICMP. Variacao media entre RTTs consecutivos fora de SAT.' >>"%PFALA%"
echo for ($j=0; $j -lt $alvos.Count; $j++) { >>"%PFALA%"
echo     if ($envTA[$j] -eq 0) { >>"%PFALA%"
echo         if ($j -lt 2) { $dg += '  ' + $nomes[$j] + ': sem amostras validas' } >>"%PFALA%"
echo         continue >>"%PFALA%"
echo     } >>"%PFALA%"
echo     $lossText = Format-Short $pctA[$j] -Loss >>"%PFALA%"
echo     $dg += '  {0}: {1}/{2} sem resposta ({3}%%). Variacao RTT: {4} ms.' -f $nomes[$j],$toTA[$j],$envTA[$j],$lossText,(Format-Short $jitA[$j]) >>"%PFALA%"
echo } >>"%PFALA%"
echo $dg += '  Picos fora de SAT nos alvos da nota: ' + $totHi >>"%PFALA%"
echo $dg += '' >>"%PFALA%"
echo $dg += '[APTIDAO POR SERVICO - ESTIMATIVA ICMP DO ALVO INTERNET]' >>"%PFALA%"
echo if ($semPares) { >>"%PFALA%"
echo     $dg += '  INCONCLUSIVA - sem pares de respostas consecutivas da internet fora de SAT.' >>"%PFALA%"
echo } elseif ($coletaIncompleta) { >>"%PFALA%"
echo     $dg += '  INCONCLUSIVA - coleta incompleta no roteador ou na internet.' >>"%PFALA%"
echo } else { >>"%PFALA%"
echo $pMax = $pctA[1] >>"%PFALA%"
echo $jMax = $jitA[1] >>"%PFALA%"
echo $rtt = $pmedA[1] >>"%PFALA%"
echo if ($pMax -le 1 -and $jMax -le 30 -and $rtt -ge 0 -and $rtt -le 150) { $sVoip = "OK" } elseif ($pMax -le 3 -and $jMax -le 50) { $sVoip = "MARGINAL" } else { $sVoip = "INVIAVEL" } >>"%PFALA%"
echo if ($pMax -le 0.5 -and $jMax -le 20 -and $rtt -ge 0 -and $rtt -le 80) { $sJogo = "OK" } elseif ($pMax -le 2 -and $jMax -le 40 -and $rtt -le 150) { $sJogo = "MARGINAL" } else { $sJogo = "RUIM" } >>"%PFALA%"
echo if ($pMax -le 2) { $sStr = "OK" } elseif ($pMax -le 5) { $sStr = "MARGINAL" } else { $sStr = "RUIM" } >>"%PFALA%"
echo if ($pMax -le 3 -and $rtt -le 300) { $sNav = "OK" } elseif ($pMax -le 5) { $sNav = "MARGINAL" } else { $sNav = "RUIM" } >>"%PFALA%"
echo $dg += '  Estimativa com perda total da internet e RTT fora de SAT. Limites de perda em porcentagem.' >>"%PFALA%"
echo $dg += "  VoIP / chamada .........: " + $sVoip + "   limite: perda 1, jitter 30 ms, RTT 150 ms" >>"%PFALA%"
echo $dg += "  Jogo online ............: " + $sJogo + "   limite: perda 0.5, jitter 20 ms, RTT 80 ms" >>"%PFALA%"
echo $dg += "  Streaming / video ICMP .: " + $sStr + "   estimativa por ping, sem medir a reproducao" >>"%PFALA%"
echo $dg += "  Navegacao / trabalho ...: " + $sNav + "   limite: perda 3, RTT 300 ms" >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($eh24 -and ($totHi -gt 0 -or $toTA[0] -gt 0)) { >>"%PFALA%"
echo $dg += "" >>"%PFALA%"
echo $dg += "[BANDA 2.4 GHZ]" >>"%PFALA%"
echo $dg += "  Faixa disputada com vizinhos, micro-ondas e Bluetooth. Repita em 5 GHz antes" >>"%PFALA%"
echo $dg += "  de concluir defeito no roteador." >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($duplo) { >>"%PFALA%"
echo $dg += "" >>"%PFALA%"
echo $dg += "[AVISO DE METODO]" >>"%PFALA%"
echo $dg += "  LAN e Wi-Fi ligados juntos. O Windows usa a rota de menor metrica, entao o" >>"%PFALA%"
echo $dg += "  resultado pode nao ser do meio que voce quer medir. Desligue um e repita." >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($semIpv6) { >>"%PFALA%"
echo $dg += "" >>"%PFALA%"
echo $dg += "[IPv6]" >>"%PFALA%"
echo $dg += "  IPv6 nao confirmado na checagem inicial." >>"%PFALA%"
echo } >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "DIAGNOSTICO" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo foreach ($x in $dg) { $rel += $x } >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "RESUMO DO VEREDITO: " + $curto >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += 'TABELA INTERNA - NOTA COMPOSTA POR ALVO' >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "  Ping medio : ate 50 EXCELENTE / 100 BOM / 150 ACEITAVEL / 200 RUIM / acima REPROVADO" >>"%PFALA%"
echo $rel += "  Ping maximo: ate 150 EXCELENTE / 300 BOM / 600 ACEITAVEL / 1000 RUIM / acima REPROVADO" >>"%PFALA%"
echo $rel += "  Jitter     : ate 5 EXCELENTE / 10 BOM / 20 ACEITAVEL / 50 RUIM / acima REPROVADO" >>"%PFALA%"
echo $rel += "  " + $perfilTabela >>"%PFALA%"
echo $rel += "  Rajada     : 2 consecutivas com contexto = PROBLEMA DETECTADO" >>"%PFALA%"
echo $rel += "               3 ou mais consecutivas = PROBLEMA GRAVE" >>"%PFALA%"
echo $rel += "  Perfil interno de diagnostico; nao equivale a tolerancia do equipamento." >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "  Toda perda registrada entra na classificacao, isolada ou em rajada." >>"%PFALA%"
echo $rel += '  Variacao: media das diferencas absolutas entre RTTs consecutivos' >>"%PFALA%"
echo $rel += "               como indicador de variacao do ping. Ate 5 ms EXCELENTE / 10 ms BOM /" >>"%PFALA%"
echo $rel += "               20 ms ACEITAVEL / 50 ms RUIM / acima REPROVADO." >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $rel += "  METODO: todas as medidas vem de ping (ICMP) e sao INDICATIVAS." >>"%PFALA%"
echo $rel += "  ICMP e tratado com prioridade menor por muitos roteadores, entao" >>"%PFALA%"
echo $rel += "  perda e latencia aqui nao equivalem ao trafego real das aplicacoes." >>"%PFALA%"
echo $rel += '  Respostas abaixo de 1 ms usam 1 ms no calculo. A resolucao do ping limita a precisao.' >>"%PFALA%"
echo $rel += '  O tratamento de pico isolado aparece na analise do destino.' >>"%PFALA%"
echo $rel += "" >>"%PFALA%"
echo $vDl = New-Object System.Collections.ArrayList >>"%PFALA%"
echo $vUp = New-Object System.Collections.ArrayList >>"%PFALA%"
echo foreach ($nomeVel in @("servidor_speed.txt","servidor_speed_up.txt")) { >>"%PFALA%"
echo $arqVel = Join-Path $pasta $nomeVel >>"%PFALA%"
echo if (Test-Path $arqVel) { >>"%PFALA%"
echo foreach ($linhaVel in (Get-Content $arqVel)) { >>"%PFALA%"
echo $tv = [string]$linhaVel >>"%PFALA%"
echo if ($tv -match "DOWNLOAD encerrado: media ([0-9]+[.,][0-9]+)") { [void]$vDl.Add([double]($Matches[1] -replace ",", ".")) } >>"%PFALA%"
echo if ($tv -match "UPLOAD encerrado: media ([0-9]+[.,][0-9]+)") { [void]$vUp.Add([double]($Matches[1] -replace ",", ".")) } >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($vDl.Count -gt 0 -or $vUp.Count -gt 0) { >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "VELOCIDADE NO SERVIDOR PROPRIO (ABA 9)" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "  Medido contra o servidor do provedor. Cada ciclo e uma volta completa." >>"%PFALA%"
echo foreach ($parVel in @(@("DOWNLOAD", $vDl), @("UPLOAD  ", $vUp))) { >>"%PFALA%"
echo $rotuloVel = $parVel[0] >>"%PFALA%"
echo $listaVel = $parVel[1] >>"%PFALA%"
echo if ($listaVel.Count -gt 0) { >>"%PFALA%"
echo $somaVel = 0.0 >>"%PFALA%"
echo $maxVel = 0.0 >>"%PFALA%"
echo $minVel = 999999.0 >>"%PFALA%"
echo foreach ($xv in $listaVel) { >>"%PFALA%"
echo $somaVel = $somaVel + $xv >>"%PFALA%"
echo if ($xv -gt $maxVel) { $maxVel = $xv } >>"%PFALA%"
echo if ($xv -lt $minVel) { $minVel = $xv } >>"%PFALA%"
echo } >>"%PFALA%"
echo $medVel = $somaVel / $listaVel.Count >>"%PFALA%"
echo $rel += ("  " + $rotuloVel + " : media " + ("{0:0.0}" -f $medVel) + " Mbps   melhor " + ("{0:0.0}" -f $maxVel) + "   pior " + ("{0:0.0}" -f $minVel) + "   (" + [string]$listaVel.Count + " ciclos)") >>"%PFALA%"
echo $tg += ($rotuloVel.Trim() + " no servidor proprio: media " + ("{0:0.0}" -f $medVel) + " Mbps") >>"%PFALA%"
echo } >>"%PFALA%"
echo } >>"%PFALA%"
echo if ($vDl.Count -eq 0) { $rel += "  DOWNLOAD : nao mediu neste laudo." } >>"%PFALA%"
echo if ($vUp.Count -eq 0) { $rel += "  UPLOAD   : nao mediu neste laudo." } >>"%PFALA%"
echo } >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "COMO LER O SCORE (0 a 100)" >>"%PFALA%"
echo $rel += "---------------------------------------------------------" >>"%PFALA%"
echo $rel += "  90 a 100 : EXCELENTE" >>"%PFALA%"
echo $rel += "  75 a 89  : BOM" >>"%PFALA%"
echo $rel += "  60 a 74  : ACEITAVEL" >>"%PFALA%"
echo $rel += "  40 a 59  : RUIM" >>"%PFALA%"
echo $rel += "  0 a 39   : CRITICO" >>"%PFALA%"
echo $rel += '  Indice interno da internet, limitado pela pior classificacao dos alvos incluidos.' >>"%PFALA%"
echo $rel += '  Pesos: perda total 40%%, RTT medio 25%%, variacao 20%%, rajada 15%%.' >>"%PFALA%"
echo $rel += '  RTT, variacao e rajadas do indice usam respostas fora de SAT.' >>"%PFALA%"
echo $rel += "=========================================================" >>"%PFALA%"
echo $topo = @() >>"%PFALA%"
echo $topo += "=========================================================" >>"%PFALA%"
echo $topo += "  RESUMO DO LAUDO" >>"%PFALA%"
echo $topo += "=========================================================" >>"%PFALA%"
echo $topo += "  Tecnico ...: " + $tec >>"%PFALA%"
echo $topo += "  Cliente ...: " + $cli >>"%PFALA%"
echo if ($aparelho) { $topo += "  Aparelho ..: " + $aparelho } >>"%PFALA%"
echo $topo += "  Conexao ...: " + $conx >>"%PFALA%"
echo $topo += "  Perfil ....: " + $perfilNome >>"%PFALA%"
echo $topo += "  Data ......: " + (Get-Date -Format "dd/MM/yyyy HH:mm") >>"%PFALA%"
echo $topo += "  RESULTADO .: " + $resultadoGeral >>"%PFALA%"
echo $topo += "  SCORE .....: " + $scoreTexto >>"%PFALA%"
echo $topo += '  Internet fora de SAT: ' + (Format-Period $periodosAlvo[1][0]) >>"%PFALA%"
echo if ($satur -eq 'S' -or $periodosAlvo[1][1].N) { $topo += '  Internet durante SAT: ' + (Format-Period $periodosAlvo[1][1]) } >>"%PFALA%"
echo $topo += '  Confianca .: ' + $conf >>"%PFALA%"
echo $topo += "" >>"%PFALA%"
echo $topo += "  " + $curto >>"%PFALA%"
echo $topo += "=========================================================" >>"%PFALA%"
echo $topo += "" >>"%PFALA%"
echo $rel = $topo + $rel >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta "VEREDITO.txt") -Value $rel -Encoding UTF8 >>"%PFALA%"
echo $notaGeral = $resultadoGeral >>"%PFALA%"
echo $resumoDiag = "" >>"%PFALA%"
echo if ($diagT.Count -ge 1) { $resumoDiag = $diagT[0] } >>"%PFALA%"
echo if ($diagT.Count -ge 2) { $resumoDiag = $resumoDiag + " " + $diagT[1] } >>"%PFALA%"
echo $tg = @('==== VEREDITO ====', ('RESULTADO: ' + $notaGeral), ('SCORE: ' + $scoreTexto)) + $alertas + @($resumoDiag, ('Confianca: ' + $conf), '') + $tg >>"%PFALA%"
echo $tg += '^>^> Veja a evidencia tecnica no ZIP.' >>"%PFALA%"
echo $tgTxt = ($tg -join "`r`n") >>"%PFALA%"
echo if ($tgTxt.Length -gt 3800) { $tgTxt = $tgTxt.Substring(0,3800) + "`r`n...(cortado - veja o ZIP)" } >>"%PFALA%"
echo Set-Content -Path (Join-Path $pasta "TELEGRAM.txt") -Value $tgTxt -Encoding UTF8 >>"%PFALA%"
echo $longo = "Teste de rede finalizado. " + $detalhe + $curto >>"%PFALA%"
echo $fala = if ($modo -eq "longo") { $longo } else { $curto } >>"%PFALA%"
echo Write-Host "" >>"%PFALA%"
echo Write-Host ($diagT -join " ") -ForegroundColor Yellow >>"%PFALA%"
echo Write-Host ("Confianca: " + $conf) -ForegroundColor Magenta >>"%PFALA%"
echo Write-Host $curto -ForegroundColor Green >>"%PFALA%"
echo if ($modo -in @('curto','longo')) { >>"%PFALA%"
echo     Write-Host 'Preparando voz. O laudo em texto ja foi salvo.' >>"%PFALA%"
echo     try { ^& $env:PVOZ -Texto $fala -ArquivoWav (Join-Path $pasta 'LAUDO_AUDIO.wav') } >>"%PFALA%"
echo     catch { Write-Warning ('Falha na leitura do laudo: ' + $_.Exception.Message) } >>"%PFALA%"
echo } >>"%PFALA%"

if /i not "%VOZ_MODO%"=="nao" call :PREPARAR_VOZ
powershell -NoProfile -ExecutionPolicy Bypass -File "%PFALA%" "%LAUDO%" "%VOZ_MODO%" "%IPV6_NO_VEREDITO%" "%TEM_IPV6%" "%DUR_REAL%" "%TECNICO%" "%CLIENTE%" "%CONEXAO%" "%GW%" "%ALVO_INTERNET%" "%SERVIDOR%" "%IPV6_USADO%" "%ALVO_EXTRA%" "%ALVO_EXTRA_IPV6%" %LIMITE_ROTEADOR% %LIMITE_INTERNET% %LIMITE_SERVIDOR% %LIMITE_IPV6% %LIMITE_EXTRA% %LIMITE_EXTRA_IPV6% "%OS_ID%" "%SATURA%" "%GW_TXT%" "%GW_MAC%"
if errorlevel 1 (
  echo [ERRO] Falha ao gerar o laudo. Os logs brutos foram preservados.
  if defined PQE if exist "%PQE%.ativo" powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PQE%" -Restore >nul 2>&1
  if defined PQE if exist "%PQE%" del /q "%PQE%" >nul 2>&1
  pause
  exit /b 1
)
if not exist "%LAUDO%\VEREDITO.txt" (
  echo [ERRO] VEREDITO.txt nao foi gerado. Confira os registros em %LAUDO%
  if defined PQE if exist "%PQE%.ativo" powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PQE%" -Restore >nul 2>&1
  if defined PQE if exist "%PQE%" del /q "%PQE%" >nul 2>&1
  pause
  exit /b 1
)
echo Laudo salvo em: "%LAUDO%\VEREDITO.txt"
if /i "%TG_ENVIAR%"=="sim" echo Preparando envio ao Telegram...
if /i not "%TG_ENVIAR%"=="sim" goto TELEGRAM_CONCLUIDO
:: =========================================================
:: ENVIO PARA O TELEGRAM (tg_send.ps1)
::   - HttpClient: SEMPRE mostra a resposta real da API
::   - Copia segura dos logs antes de zipar (arquivo em uso)
:: =========================================================
set "PTG=%TEMP%\tg_send_%STAMP%_%RANDOM%.ps1"
del "%PTG%" >nul 2>&1
echo param($pasta, $tec, $cliNome, $os) >>"%PTG%"
echo $token = "%TG_TOKEN%" >>"%PTG%"
echo $chat  = "%TG_CHAT%" >>"%PTG%"
echo [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 >>"%PTG%"
echo Add-Type -AssemblyName System.Net.Http >>"%PTG%"
echo $api = "https://api.telegram.org/bot" + $token >>"%PTG%"
echo $cli = New-Object System.Net.Http.HttpClient >>"%PTG%"
echo $cli.Timeout = [TimeSpan]::FromMinutes(5) >>"%PTG%"
echo Write-Host "" >>"%PTG%"
echo Write-Host "Enviando laudo para o Telegram...  [MODULO TELEGRAM v%VER%]" -ForegroundColor Cyan >>"%PTG%"
echo Write-Host ("  chat_id: " + $chat) -ForegroundColor DarkGray >>"%PTG%"
echo $arqMsg = Join-Path $pasta "TELEGRAM.txt" >>"%PTG%"
echo $msg = "" >>"%PTG%"
echo if (Test-Path $arqMsg) { $msg = [string](Get-Content $arqMsg -Raw -Encoding UTF8) } >>"%PTG%"
echo if ([string]::IsNullOrWhiteSpace($msg)) { $msg = "Laudo de rede finalizado - Tecnico: " + $tec } >>"%PTG%"
echo if ($msg.Length -gt 4000) { $msg = $msg.Substring(0,4000) } >>"%PTG%"
echo try { >>"%PTG%"
echo $f1 = New-Object System.Net.Http.MultipartFormDataContent >>"%PTG%"
echo $f1.Add((New-Object System.Net.Http.StringContent($chat, [System.Text.Encoding]::UTF8)), "chat_id") >>"%PTG%"
echo $f1.Add((New-Object System.Net.Http.StringContent($msg, [System.Text.Encoding]::UTF8)), "text") >>"%PTG%"
echo $r1 = $cli.PostAsync(($api + "/sendMessage"), $f1).Result >>"%PTG%"
echo $b1 = $r1.Content.ReadAsStringAsync().Result >>"%PTG%"
echo if ($r1.IsSuccessStatusCode) { Write-Host "  [OK] Resumo enviado." -ForegroundColor Green } >>"%PTG%"
echo else { Write-Host ("  [FALHA] sendMessage HTTP " + [int]$r1.StatusCode) -ForegroundColor Red; Write-Host ("  [TELEGRAM] " + $b1) -ForegroundColor Yellow } >>"%PTG%"
echo } catch { Write-Host ("  [ERRO] sendMessage: " + $_.Exception.Message) -ForegroundColor Red } >>"%PTG%"
echo $stage = Join-Path $env:TEMP ("stage_" + (Split-Path $pasta -Leaf)) >>"%PTG%"
echo if (Test-Path $stage) { Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue } >>"%PTG%"
echo New-Item -ItemType Directory -Path $stage -Force ^| Out-Null >>"%PTG%"
echo foreach ($f in (Get-ChildItem -Path $pasta -File)) { >>"%PTG%"
echo try { >>"%PTG%"
echo $ent = New-Object System.IO.FileStream($f.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite) >>"%PTG%"
echo $sai = New-Object System.IO.FileStream((Join-Path $stage $f.Name), [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None) >>"%PTG%"
echo $ent.CopyTo($sai) >>"%PTG%"
echo $sai.Close() >>"%PTG%"
echo $ent.Close() >>"%PTG%"
echo } catch { Write-Host ("  [aviso] arquivo em uso, pulei: " + $f.Name) -ForegroundColor DarkYellow } >>"%PTG%"
echo } >>"%PTG%"
echo $zip = Join-Path $env:TEMP ((Split-Path $pasta -Leaf) + ".zip") >>"%PTG%"
echo try { >>"%PTG%"
echo if (Test-Path $zip) { Remove-Item $zip -Force } >>"%PTG%"
echo Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zip -Force >>"%PTG%"
echo $f2 = New-Object System.Net.Http.MultipartFormDataContent >>"%PTG%"
echo $f2.Add((New-Object System.Net.Http.StringContent($chat, [System.Text.Encoding]::UTF8)), "chat_id") >>"%PTG%"
echo $f2.Add((New-Object System.Net.Http.StringContent(("Laudo completo - Tecnico: " + $tec + " - Cliente: " + $cliNome + " - O.S.: " + $os), [System.Text.Encoding]::UTF8)), "caption") >>"%PTG%"
echo $fs = [System.IO.File]::OpenRead($zip) >>"%PTG%"
echo $sc = New-Object System.Net.Http.StreamContent($fs) >>"%PTG%"
echo $f2.Add($sc, "document", [System.IO.Path]::GetFileName($zip)) >>"%PTG%"
echo $r2 = $cli.PostAsync(($api + "/sendDocument"), $f2).Result >>"%PTG%"
echo $b2 = $r2.Content.ReadAsStringAsync().Result >>"%PTG%"
echo $fs.Close() >>"%PTG%"
echo if ($r2.IsSuccessStatusCode) { Write-Host "  [OK] ZIP do laudo enviado." -ForegroundColor Green } >>"%PTG%"
echo else { Write-Host ("  [FALHA] sendDocument HTTP " + [int]$r2.StatusCode) -ForegroundColor Red; Write-Host ("  [TELEGRAM] " + $b2) -ForegroundColor Yellow } >>"%PTG%"
echo } catch { Write-Host ("  [ERRO] ZIP: " + $_.Exception.Message) -ForegroundColor Red } >>"%PTG%"
echo Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue >>"%PTG%"
echo Write-Host "" >>"%PTG%"
echo Write-Host "  'chat not found' = ID errado / 'bot is not a member' = adicione o bot no grupo" -ForegroundColor DarkGray >>"%PTG%"

powershell -NoProfile -ExecutionPolicy Bypass -File "%PTG%" "%LAUDO%" "%TECNICO%" "%CLIENTE%" "%OS_ID%"
:TELEGRAM_CONCLUIDO

:: TELA FINAL
echo.
echo =========================================================================
echo    FINALIZADO - Tecnico: %TECNICO%  -  Cliente: %CLIENTE%
echo    Conexao: %CONEXAO%   -   TESTE DE %DUR_REAL%
echo =========================================================================
if defined TRIAGEM_RAPIDA echo   TRIAGEM RAPIDA - nao aprova o aparelho. Confirme em %MINUTOS_RECOMENDADOS% min.
if exist "%LAUDO%\VEREDITO.txt" findstr /b /c:"  RESULTADO .:" /c:"  SCORE .....:" "%LAUDO%\VEREDITO.txt"
echo   PERDA TOTAL - MIN, MEDIA E MAX EM MILISSEGUNDOS E PICOS FORA DE SAT
if exist "%LAUDO%\RESUMO_PING.txt" (
  type "%LAUDO%\RESUMO_PING.txt"




) else (
  echo   [AVISO] Consulte as medidas no VEREDITO.txt.
)
echo   Toda perda registrada entra na classificacao. Rajada agrava a nota.
echo   Compare os destinos e confirme por cabo antes de atribuir a perda ao aparelho.
echo.
if exist "%LAUDO%\VELOCIDADE_RESUMO.txt" type "%LAUDO%\VELOCIDADE_RESUMO.txt"
echo.
echo  LAUDO TECNICO : %LAUDO%\VEREDITO.txt
echo  PASTA COMPLETA: %LAUDO%
echo.
if defined TRIAGEM_RAPIDA goto SEM_TRACERT_TRIAGEM
echo  Tracando a rota ate a internet (tracert) - aguarde...
:: -4 fixa IPv4 / -h 30 igual ao tracert manual / -w 3000 da tempo do
:: roteador montar o ICMP de resposta - ele faz isso com prioridade baixa
:: ATENCAO: dentro dos parenteses NAO pode comentario nem parentese solto
(
echo ===== ROTA ATE %ALVO_INTERNET% ^(tracert^) =====
echo Data: %date% %time%
echo.
tracert -4 -d -h 30 -w 3000 %ALVO_INTERNET%
) > "%LAUDO%\ROTA_tracert.txt" 2>&1
:: mostra na tela tambem, como antes
type "%LAUDO%\ROTA_tracert.txt"
echo.
echo  Rota salva em ROTA_tracert.txt
echo.
:SEM_TRACERT_TRIAGEM
if defined PQE if exist "%PQE%.ativo" powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%PQE%" -Restore >nul 2>&1
:: Limpar somente nomes definidos e arquivos existentes. Nunca passar "" ao DEL.
for %%V in (PBEEP PFALA PWAIT PTG PNET PCHK PSAN PCTRL PVEL PMET PFIM speed_BAT fast_BAT PVOZ PQE PCONEXAO) do if defined %%V (
  if exist "!%%V!" if not exist "!%%V!\" del /q "!%%V!" >nul 2>&1
)
for %%F in ("%LAUDO%\_sat_speed.flag" "%LAUDO%\_sat_fast.flag") do if exist "%%~fF" del /q "%%~fF" >nul 2>&1
rem Sinal desta coleta preservado em _controle para impedir novas rodadas.
echo.
if exist "%LAUDO%\VEREDITO.txt" echo Laudo tecnico salvo em: %LAUDO%\VEREDITO.txt
echo Continuando para o assistente de IA...
echo.

:: =========================================================
:: ASSISTENTE DE IA - ate 10 perguntas sobre o teste
:: =========================================================
call :ASSISTENTE_IA
if defined PIA if exist "%PIA%" del /q "%PIA%" >nul 2>&1

echo.
pause
endlocal
exit /b 0

:: SUB-ROTINA: LOCALIZAR
:: =========================================================
:: SUB-ROTINA: CHECAR ATUALIZACAO NO GITHUB
:: =========================================================
:CHECAR_ATUALIZACAO
if /i not "%CHECAR_UPDATE%"=="sim" goto :eof
set "VERSAO_REMOTA="
set "UPD_ID=%STAMP%_%RANDOM%_%RANDOM%"
set "FVER=%TEMP%\lr_versao_%UPD_ID%.txt"
set "NOTAS=%TEMP%\lr_notas_%UPD_ID%.txt"
for %%t in (1 2 3) do (
  set "TENT=%%t"
  call :TENTAR_VER
  if defined VERSAO_REMOTA goto VER_OK
)
echo   Nao consegui ler a versao no GitHub apos 3 tentativas.
echo   Seguindo com a versao instalada. Confira o acesso a raw.githubusercontent.com.
call :LIMPAR_UPDATE
timeout /t 2 >nul
goto :eof

:TENTAR_VER
echo   Verificando atualizacoes... tentativa %TENT% de 3
call :BAIXAR_ARQUIVO_UPDATE "%URL_VERSAO%" "%FVER%" 8
if errorlevel 1 goto :eof
for /f "delims=" %%v in ('powershell -NoProfile -NonInteractive -Command "$v=[IO.File]::ReadAllText($env:FVER).Trim(); if($v -cmatch '\A[1-9][0-9]{0,8}\z'){ $v }" ^<nul 2^>nul') do set "VERSAO_REMOTA=%%v"
goto :eof

:BAIXAR_ARQUIVO_UPDATE
setlocal DisableDelayedExpansion
set "LR_UP_URL=%~1"
set "LR_UP_DEST=%~2"
set "LR_UP_TEMPO=%~3"
if exist "%LR_UP_DEST%" del /q "%LR_UP_DEST%" >nul 2>&1
if exist "%SystemRoot%\System32\curl.exe" (
  "%SystemRoot%\System32\curl.exe" --disable --fail --silent --location --connect-timeout 4 --max-time %LR_UP_TEMPO% --output "%LR_UP_DEST%" "%LR_UP_URL%" <nul
  if not errorlevel 1 (endlocal & exit /b 0)
)
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -Uri $env:LR_UP_URL -OutFile $env:LR_UP_DEST -UseBasicParsing -TimeoutSec ([int]$env:LR_UP_TEMPO) -ErrorAction Stop; exit 0 } catch { exit 1 }" <nul >nul 2>&1
if not errorlevel 1 (endlocal & exit /b 0)
if exist "%LR_UP_DEST%" del /q "%LR_UP_DEST%" >nul 2>&1
endlocal & exit /b 1

:LIMPAR_UPDATE
for %%V in (FVER NOTAS) do if defined %%V if exist "!%%V!" del /q "!%%V!" >nul 2>&1
goto :eof

:VER_OK
set /a "VL=%VERSAO_LOCAL%" 2>nul
set /a "VR=%VERSAO_REMOTA%" 2>nul
if not defined VR goto :eof
:: iguais = nada a fazer
if %VR% EQU %VL% (echo   Voce ja esta na versao publicada ^(v%VERSAO_LOCAL%^). & call :LIMPAR_UPDATE & timeout /t 2 >nul & goto :eof)
:: define o sentido: subir (nova) ou voltar (retorno a uma versao anterior)
set "DIRECAO=ATUALIZAR"
set "PALAVRA=atualizacao disponivel"
if %VR% LSS %VL% (set "DIRECAO=RETORNAR" & set "PALAVRA=RETORNO de versao solicitado")

call :BAIXAR_ARQUIVO_UPDATE "%URL_NOTAS%" "%NOTAS%" 8

cls
echo =====================================================
echo            %PALAVRA%
echo =====================================================
echo.
echo   Sua versao no PC : v%VERSAO_LOCAL%
echo   Versao publicada : v%VERSAO_REMOTA%
echo.
if exist "%NOTAS%" (
  echo   Novidades:
  for /f "usebackq delims=" %%l in ("%NOTAS%") do echo     %%l
  echo.
)
:MENU_UPDATE
echo   O que deseja fazer?
echo     [1] Aplicar agora (baixar a versao publicada e reiniciar)
echo     [2] Baixar manualmente (abre o link do repositorio no navegador)
echo     [3] Continuar na versao atual
echo.
choice /c 123 /n /m "  Escolha 1, 2 ou 3: "
set "RESP_UP=%ERRORLEVEL%"
if "%RESP_UP%"=="1" goto FAZER_UPDATE
if "%RESP_UP%"=="2" goto UPDATE_MANUAL
if "%RESP_UP%"=="3" goto RECUSAR_UPDATE
goto MENU_UPDATE

:RECUSAR_UPDATE
color 0C
echo.
echo   #############################################################
echo   #                    A T E N C A O                         #
echo   #############################################################
echo.
echo   Voce escolheu NAO atualizar.
echo.
echo   Rodar uma versao ANTIGA pode causar:
echo     - erros e travamentos ja corrigidos na versao nova;
echo     - diagnostico incorreto ou incompleto;
echo     - envio ao Telegram com problema;
echo     - falta de recursos novos.
echo.
echo   Recomendado: atualizar sempre para a versao mais recente.
echo.
choice /c SN /n /m "  Continuar mesmo assim na versao antiga? [S/N]: "
if errorlevel 2 (color 0A & cls & goto MENU_UPDATE)
color 0A
echo.
echo   Ok, mantendo a versao atual por sua conta e risco.
call :LIMPAR_UPDATE
timeout /t 2 >nul
goto :eof

:UPDATE_MANUAL
:: deriva o endereco da pagina do repo a partir do RAW_BASE
set "URL_PAGINA=%RAW_BASE:raw.githubusercontent.com=github.com%"
set "URL_PAGINA=%URL_PAGINA:/main/=%"
cls
echo =====================================================
echo            DOWNLOAD MANUAL DA ATUALIZACAO
echo =====================================================
echo.
echo   Abrindo o repositorio no seu navegador...
echo.
echo   Se nao abrir sozinho, copie e cole este endereco:
echo   %URL_PAGINA%
echo.
echo   No site, abra o arquivo LAUDO_REDE.bat e clique em
echo   "Download raw file" (ou no botao de download / Raw).
echo   Depois substitua o arquivo antigo pelo novo.
echo.
echo   Link direto do arquivo:
echo   %URL_SCRIPT%
echo.
start "" "%URL_PAGINA%"
call :LIMPAR_UPDATE
echo   Pressione uma tecla para continuar na versao atual...
pause >nul
goto :eof

:FAZER_UPDATE
echo.
echo   Baixando a nova versao...
set "NOVO=%AQUI%LAUDO_REDE_%UPD_ID%.new"
call :BAIXAR_ARQUIVO_UPDATE "%URL_SCRIPT%" "%NOVO%" 20
if errorlevel 1 goto FALHA_DOWNLOAD_UPDATE
for %%A in ("%NOVO%") do set "TAM_NOVO=%%~zA"
if not defined TAM_NOVO goto FALHA_DOWNLOAD_UPDATE
if %TAM_NOVO% LSS 2000 goto FALHA_DOWNLOAD_UPDATE
powershell -NoProfile -NonInteractive -Command "try { $c=[IO.File]::ReadAllText($env:NOVO); if($c -cmatch ('(?m)^set '+[char]34+'VER='+$env:VERSAO_REMOTA+[char]34+'\r?$')) { exit 0 } } catch {}; exit 1" <nul >nul 2>&1
if errorlevel 1 (
  echo   [FALHA] A versao do .bat baixado difere da versao anunciada no GitHub.
  goto FALHA_DOWNLOAD_UPDATE
)
call :LIMPAR_UPDATE

set "UPD=%TEMP%\lr_update_%UPD_ID%.bat"
set "EU=%~f0"
>"%UPD%" echo @echo off
>>"%UPD%" echo chcp 65001 ^>nul
>>"%UPD%" echo title Atualizando LAUDO DE REDE...
>>"%UPD%" echo powershell -NoProfile -NonInteractive -Command "Start-Sleep -Seconds 2" ^<nul
>>"%UPD%" echo copy /y "%NOVO%" "%EU%" ^>nul
>>"%UPD%" echo if errorlevel 1 goto FALHA_APLICAR
>>"%UPD%" echo if exist "%NOVO%" del "%NOVO%" ^>nul 2^>^&1
>>"%UPD%" echo start "" "%EU%"
>>"%UPD%" echo ^(goto^) 2^>nul ^& del "%%~f0"
>>"%UPD%" echo exit /b 0
>>"%UPD%" echo :FALHA_APLICAR
>>"%UPD%" echo echo   [FALHA] Nao consegui substituir o arquivo do laudo.
>>"%UPD%" echo echo   O arquivo baixado ficou salvo em "%NOVO%".
>>"%UPD%" echo pause
>>"%UPD%" echo exit /b 1
if not exist "%UPD%" goto FALHA_DOWNLOAD_UPDATE
echo   Atualizando e reiniciando...
start "" cmd /d /c "%UPD%"
exit

:FALHA_DOWNLOAD_UPDATE
echo   [FALHA] Nao consegui preparar a atualizacao. Seguindo com a versao atual.
if exist "%NOVO%" del /q "%NOVO%" >nul 2>&1
call :LIMPAR_UPDATE
timeout /t 2 >nul
goto :eof

:: =========================================================
:: SUB-ROTINA: CARREGAR / CRIAR CONFIG.INI (Telegram)
:: =========================================================
:CARREGAR_CONFIG
if not exist "%CFG_DIR%" mkdir "%CFG_DIR%" >nul 2>&1
set "CFG_OK=1"
:: (1) da pra CRIAR arquivo novo nesta pasta?
break>"%CFG_DIR%\_t.tmp" 2>nul
if exist "%CFG_DIR%\_t.tmp" (del "%CFG_DIR%\_t.tmp" >nul 2>&1) else (set "CFG_OK=0")
:: (2) e da pra REGRAVAR os arquivos que JA existem?  A pasta pode
::     aceitar arquivo novo mas travar a regravacao do velocidade.ini
::     de uma execucao ANTERIOR (as vezes aberta como admin) -> era
::     isso que gerava a enxurrada de "Acesso negado".
if "%CFG_OK%"=="1" call :LR_PODE_ESCREVER "%CFG_DIR%\config.ini"     || set "CFG_OK=0"
if "%CFG_OK%"=="1" call :LR_PODE_ESCREVER "%CFG_DIR%\velocidade.ini" || set "CFG_OK=0"
if "%CFG_OK%"=="0" (
  set "CFG_DIR=%APPDATA%\LaudoRede"
  set "CFG=%APPDATA%\LaudoRede\config.ini"
  if not exist "%APPDATA%\LaudoRede" mkdir "%APPDATA%\LaudoRede" >nul 2>&1
)
:: re-afirma o caminho final fora do bloco (delayed -> normal)
set "CFG=!CFG!"
set "CFG_DIR=!CFG_DIR!"

if exist "%CFG%" (
  for /f "usebackq tokens=1,* delims==" %%a in ("%CFG%") do (
    if /i "%%a"=="TG_TOKEN" set "TG_TOKEN=%%b"
    if /i "%%a"=="TG_CHAT" set "TG_CHAT=%%b"
    if /i "%%a"=="TG_ENVIAR" set "TG_ENVIAR=%%b"
    if /i "%%a"=="IA_KEY" set "IA_KEY=%%b"
  )
)
:: --- higieniza a IA_KEY lida do config.ini (corrige linha corrompida/colada errada) ---
if defined IA_KEY (
  set "IA_KEY_OK=!IA_KEY!"
  set "IA_KEY_OK=!IA_KEY_OK:"=!"
  set "IA_KEY_OK=!IA_KEY_OK:^=!"
  set "IA_KEY_OK=!IA_KEY_OK:&=!"
  set "IA_KEY_OK=!IA_KEY_OK:|=!"
  set "IA_KEY_OK=!IA_KEY_OK:<=!"
  set "IA_KEY_OK=!IA_KEY_OK:>=!"
  if not "!IA_KEY_OK!"=="!IA_KEY!" (
    echo   [aviso] A IA_KEY salva no config.ini estava corrompida ^(caractere invalido^). Vou pedir a chave de novo.
    set "IA_KEY="
  ) else (
    set "IA_KEY=!IA_KEY_OK!"
  )
  set "IA_KEY_OK="
)
if defined TG_TOKEN if defined TG_CHAT if defined IA_KEY goto :eof

:: --- so pede o que realmente estiver faltando (Telegram e IA sao independentes) ---
if defined TG_TOKEN if defined TG_CHAT goto PULA_TELEGRAM_INICIAL

cls
echo =====================================================
echo         CONFIGURACAO INICIAL DO TELEGRAM
echo =====================================================
echo.
echo   Primeira execucao neste computador.
echo   Os dados ficam salvos e NAO serao perguntados de novo,
echo   nem quando o script se atualizar pelo GitHub.
echo.
echo   Onde fica salvo: %CFG%
echo.
echo   Enviar os laudos para o Telegram?
set "QTG="
set /p "QTG=  [S] Sim  /  [N] Nao: "
if /i not "%QTG%"=="S" (set "TG_ENVIAR=nao" & set "TG_TOKEN=x" & set "TG_CHAT=x" & goto PULA_TELEGRAM_INICIAL)
set "TG_ENVIAR=sim"
echo.
echo   TOKEN do bot ^(BotFather^). Ex: 123456:AAF...
set /p "TG_TOKEN=  Token: "
if defined TG_TOKEN set "TG_TOKEN=%TG_TOKEN:"=%"
echo.
echo   CHAT ID do grupo ^(comeca com -100...^).
set /p "TG_CHAT=  Chat ID: "
if defined TG_CHAT set "TG_CHAT=%TG_CHAT:"=%"

:PULA_TELEGRAM_INICIAL
:: --- chave da IA (assistente no final) - opcional ---
if not defined IA_KEY (
  echo.
  echo   -----------------------------------------------------
  echo   ASSISTENTE DE IA ^(opcional^)
  echo   No final do teste voce pode fazer perguntas a uma IA.
  echo   Precisa de uma chave da DeepSeek. Deixe em branco
  echo   para nao usar.
  echo   -----------------------------------------------------
  set "IA_KEY="
  set /p "IA_KEY=  Cole a chave da IA (ou ENTER para pular): "
  if defined IA_KEY set "IA_KEY=!IA_KEY:"=!"
  if defined IA_KEY set "IA_KEY=!IA_KEY:^=!"
  if defined IA_KEY set "IA_KEY=!IA_KEY:&=!"
  if defined IA_KEY set "IA_KEY=!IA_KEY:|=!"
  if defined IA_KEY set "IA_KEY=!IA_KEY:<=!"
  if defined IA_KEY set "IA_KEY=!IA_KEY:>=!"
  if not defined IA_KEY set "IA_KEY=x"
)

:GRAVA_CONFIG
>"%CFG%" echo TG_ENVIAR=%TG_ENVIAR%
>>"%CFG%" echo TG_TOKEN=%TG_TOKEN%
>>"%CFG%" echo TG_CHAT=%TG_CHAT%
>>"%CFG%" echo IA_KEY=!IA_KEY!
echo.
echo   Configuracao salva em %CFG%
timeout /t 2 >nul
goto :eof

:: =========================================================
:: SUB-ROTINA: ASSISTENTE DE IA (OpenRouter)
::   - ate 10 perguntas por execucao
::   - manda os dados do teste junto para respostas uteis
::   - a chave vem do config (IA_KEY), nunca do codigo
:: =========================================================
:ASSISTENTE_IA
if not defined IA_KEY goto IA_SEM_CHAVE
if /i "%IA_KEY%"=="x" goto IA_SEM_CHAVE

:: monta um resumo curto do teste pra dar contexto a IA
set "CTX=DADOS DO TESTE (unica fonte de numeros). O.S.: %OS_ID%. Tecnico: %TECNICO%. Cliente: %CLIENTE%. Conexao informada pelo tecnico: %CONEXAO%. Gateway: %GW%. Duracao registrada: %DUR_REAL%. Teste principal: %MINUTOS_RECOMENDADOS% minutos. Respeite o resultado preliminar de coletas mais curtas. Speedtest habilitado durante a coleta (S/N): %SATURA%. [SAT] marca teste ativo e NAO descarta falha sob carga. Ping geral usa amostras fora de [SAT] e perda geral inclui [SAT]. Quando faltarem dados, informe a limitacao. Nao deduza travamentos ou qualidade de reproducao de video pelo ping. Nao confirme nem exclua defeito na ONU com ping apenas. NAO MEDIDO NESTE TESTE: quantidade de dispositivos conectados, potencia optica, canal Wi-Fi, velocidade contratada, consumo de banda. As medidas vem de ping (ICMP) e sao indicativas, nao equivalem ao trafego real. A variacao de ping e a media das diferencas absolutas entre RTTs ICMP consecutivos. Medicoes por destino a seguir:"
set "CTX=!CTX! A classificacao por destino considera tambem rajadas e latencia. Para atribuir perda a um aparelho, compare cabo e Wi-Fi e os diferentes destinos."
if exist "%LAUDO%\PERDA_PACOTES.csv" (
  for /f "usebackq skip=1 tokens=1,2,3,4,6,7,9,10,11 delims=;" %%a in ("%LAUDO%\PERDA_PACOTES.csv") do (
    set "CTX=!CTX! [destino %%a: %%c/%%b perdidos, %%d por cento, fora de SAT media %%e ms, max %%f ms, classe %%g, erros de envio %%h e DNS %%i]"
  )
)
if exist "%LAUDO%\SOB_CARGA.csv" (
  for /f "usebackq skip=1 tokens=1,2,3,5,8,9,10 delims=;" %%a in ("%LAUDO%\SOB_CARGA.csv") do (
    if "%%b"=="SOB CARGA [SAT]" if not "%%c"=="0" set "CTX=!CTX! [SAT %%a: %%d/%%c perdidos, media %%e ms, max %%f ms, maior sequencia de perdas %%g]"
  )
)

:: =========================================================
:: 1) LAUDO AUTOMATICO DA IA (analise do teste)
:: =========================================================
echo.
echo =====================================================
echo          ANALISE DA IA - LAUDO AUTOMATICO
echo =====================================================
echo.
echo   Analisando o resultado do teste, aguarde...
set "PERG=Comece pelo veredito e pela nota oficiais se disponiveis. Analise os dados por destino durante e fora do Speedtest. Explique as limitacoes e o proximo teste. Nao atribua uma causa sem evidencia."


powershell -NoProfile -ExecutionPolicy Bypass -File "%PIA%" "!IA_KEY!" "%LAUDO%\LAUDO_IA.txt"
echo.
echo   -----------------------------------------------------
echo   A IA pode cometer erros. Confira sempre os numeros do
echo   laudo tecnico ^(VEREDITO.txt^) antes de decidir.
echo   -----------------------------------------------------
if exist "%LAUDO%\LAUDO_IA.txt" echo   Analise salva em: %LAUDO%\LAUDO_IA.txt
echo.

:: =========================================================
:: 2) ASSISTENTE - ate 10 perguntas
:: =========================================================
echo.
echo =====================================================
echo             ASSISTENTE DE IA
echo =====================================================
echo.
echo   Voce pode fazer ate 10 perguntas sobre o teste
echo   ou sobre redes em geral. Digite "sair" para encerrar.
echo.

set "NPERG=0"
:LOOP_IA
if %NPERG% GEQ 10 (
  echo.
  echo   Limite de 10 perguntas atingido.
  goto :eof
)
set /a "SOBRAM=10-%NPERG%"
echo.
echo   (Perguntas restantes: %SOBRAM%)
set "PERG="
set /p "PERG=  Sua pergunta: "
if not defined PERG goto LOOP_IA
if /i "!PERG!"=="sair" goto :eof
set /a "NPERG=%NPERG%+1"






echo.
echo   Consultando a IA...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PIA%" "!IA_KEY!"
goto LOOP_IA

:IA_SEM_CHAVE
echo.
echo   -----------------------------------------------------
echo   ASSISTENTE DE IA nao ativado neste computador.
echo   Nao ha chave da IA no arquivo de configuracao:
echo   %CFG%
echo   Falta a linha  IA_KEY=  com a chave da DeepSeek.
echo   Sem ela nao tem analise automatica nem perguntas.
echo   -----------------------------------------------------
timeout /t 6 >nul
goto :eof

:: =========================================================
:: GRAVA a base de conhecimento (para a IA consultar)
::   fica em ProgramData\LaudoRede\base_conhecimento.txt
:: =========================================================
:: tenta preparar o arquivo da base na pasta %KB_DIR% (testa o ARQUIVO, nao so a pasta)
:KB_TENTAR
set "KB_OK="
if not exist "%KB_DIR%" mkdir "%KB_DIR%" >nul 2>&1
if not exist "%KB_DIR%" goto :eof
set "KB=%KB_DIR%\base_conhecimento.txt"
attrib -r -h -s "%KB%" >nul 2>&1
del "%KB%" >nul 2>&1
if exist "%KB%" goto :eof
break>"%KB%" 2>nul
if exist "%KB%" set "KB_OK=1"
goto :eof

:GRAVAR_BASE
set "KB_OK="
set "KB_DIR=%ProgramData%\LaudoRede"
call :KB_TENTAR
if defined KB_OK goto KB_PRONTO
set "KB_DIR=%APPDATA%\LaudoRede"
call :KB_TENTAR
if defined KB_OK goto KB_PRONTO
set "KB_DIR=%TEMP%\LaudoRede"
call :KB_TENTAR
if defined KB_OK goto KB_PRONTO
echo.
echo   [AVISO] Nao consegui gravar a base de conhecimento.
echo           A IA vai responder so com os dados do teste.
goto :eof

:KB_PRONTO
echo BASE DE CONHECIMENTO TECNICA - REDES FTTH/GPON/WI-FI  ^(v2 EXPANDIDA^)>>"%KB%"
echo Manual de referencia para o assistente de IA do LAUDO DE REDE.>>"%KB%"
echo Responda o tecnico usando estas informacoes com precisao e objetividade.>>"%KB%"
echo Portugues do Brasil, direto e pratico. Nunca inventar numero.>>"%KB%"
echo.>>"%KB%"
echo INDICE>>"%KB%"
echo  1  FIBRA OPTICA E GPON>>"%KB%"
echo  2  WI-FI>>"%KB%"
echo  3  MEDIDAS DE REDE ^(PING, JITTER, PERDA, MTU, BUFFERBLOAT^)>>"%KB%"
echo  4  PROBLEMAS COMUNS E SOLUCOES>>"%KB%"
echo  5  PROCEDIMENTOS RAPIDOS ^(CMD, DNS, TESTES^)>>"%KB%"
echo  6  EQUIPAMENTOS E TERMOS>>"%KB%"
echo  7  COMO O ASSISTENTE DEVE RESPONDER>>"%KB%"
echo  8  CONFIGURACAO DE ROTEADORES>>"%KB%"
echo  9  CASOS DE CAMPO ^(exemplos reais^)>>"%KB%"
echo 10  CABOS DE REDE>>"%KB%"
echo 11  REFERENCIA RAPIDA ^(TABELA MENTAL^)>>"%KB%"
echo 12  AUTENTICACAO E ENDERECAMENTO ^(PPPoE, IPoE, DHCP^)>>"%KB%"
echo 13  IPv6, CGNAT E ABERTURA DE PORTAS ^(JOGO/CAMERA^)>>"%KB%"
echo 14  DNS EM PROFUNDIDADE>>"%KB%"
echo 15  VoIP / TELEFONIA NA ONU>>"%KB%"
echo 16  IPTV / STREAMING / MULTICAST>>"%KB%"
echo 17  TR-069 / PROVISIONAMENTO REMOTO ^(ACS^)>>"%KB%"
echo 18  SEGURANCA DE REDE>>"%KB%"
echo 19  MARCAS E MODELOS COMUNS NO BRASIL>>"%KB%"
echo 20  FERRAMENTAS DE DIAGNOSTICO ^(SOFTWARE E CAMPO^)>>"%KB%"
echo 21  MESH x REPETIDOR x AP x PLC>>"%KB%"
echo 22  GLOSSARIO GRANDE>>"%KB%"
echo 23  FLUXOGRAMAS DE DECISAO ^(ARVORE DE ATENDIMENTO^)>>"%KB%"
echo 24  ERROS E MITOS COMUNS>>"%KB%"
echo 25  CASOS DE CAMPO AVANCADOS>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 1 - FIBRA OPTICA E GPON>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 1.1 POTENCIA OPTICA RECEBIDA ^(Rx^) NA ONU ===>>"%KB%"
echo Faixa do padrao GPON ^(luz que a ONU RECEBE da rede^):>>"%KB%"
echo - -8 a -20 dBm  = BOM/OTIMO. Trabalha tranquilo.>>"%KB%"
echo - -21 a -24 dBm = ACEITAVEL. Funciona, fique de olho.>>"%KB%"
echo - -25 a -26 dBm = FRACO. Instabilidade comeca a aparecer.>>"%KB%"
echo - -27 dBm       = LIMITE. Muito perto de cair.>>"%KB%"
echo - abaixo de -27 = CRITICO. ONU perde sync ^(LOS acende^).>>"%KB%"
echo - acima de -8 ^(ex -5, -3^) = FORTE DEMAIS. Satura o receptor,>>"%KB%"
echo   da erro de CRC, precisa de atenuador optico.>>"%KB%"
echo LEMBRE: mais negativo = mais fraco. -18 e melhor que -25.>>"%KB%"
echo Diferenca de 3 dB = metade ^(ou dobro^) da potencia.>>"%KB%"
echo Diferenca de 10 dB = 10x mais/menos potencia.>>"%KB%"
echo.>>"%KB%"
echo === 1.2 POTENCIA TRANSMITIDA ^(Tx^) PELA ONU ===>>"%KB%"
echo Normal: +0.5 a +5 dBm.>>"%KB%"
echo - Tx muito baixo ou muito alto = ONU com defeito no laser.>>"%KB%"
echo - Tx zero = ONU nao esta transmitindo ^(defeito ou desligada^).>>"%KB%"
echo - Tx alto demais junto com Rx normal pode indicar ONU forcando>>"%KB%"
echo   laser por temperatura ou fim de vida do componente.>>"%KB%"
echo.>>"%KB%"
echo === 1.3 COMPRIMENTOS DE ONDA ^(WAVELENGTHS^) NO GPON ===>>"%KB%"
echo - 1490 nm = downstream ^(OLT -^> ONU^), os dados que chegam.>>"%KB%"
echo - 1310 nm = upstream ^(ONU -^> OLT^), os dados que sobem.>>"%KB%"
echo - 1550 nm = video overlay/RF ^(CATV^), quando existe TV na fibra.>>"%KB%"
echo Em XGS-PON muda: 1577 nm down e 1270 nm up.>>"%KB%"
echo Nunca olhar direto na fibra: laser invisivel, cega de verdade.>>"%KB%"
echo.>>"%KB%"
echo === 1.4 GPON x XGS-PON x EPON ^(diferencas^) ===>>"%KB%"
echo - GPON: 2.488 Gbps down / 1.244 Gbps up ^(compartilhado no PON^).>>"%KB%"
echo - XGS-PON: 10 Gbps simetrico. Usado em planos altos/empresarial.>>"%KB%"
echo - EPON/10G-EPON: padrao alternativo, menos comum no BR residencial.>>"%KB%"
echo O compartilhamento e por PON: varios clientes dividem a banda do>>"%KB%"
echo splitter. Por isso ^"a noite fica lento^" pode ser saturacao do PON.>>"%KB%"
echo.>>"%KB%"
echo === 1.5 ATENUACAO / PERDA NA FIBRA ===>>"%KB%"
echo Cada elemento tira um pouco do sinal:>>"%KB%"
echo - Fibra: ~0.3 a 0.4 dB por km ^(1490nm downstream^).>>"%KB%"
echo - Conector: ~0.3 a 0.5 dB cada.>>"%KB%"
echo - Emenda por fusao: ~0.05 a 0.1 dB ^(boa emenda^).>>"%KB%"
echo - Emenda mecanica: ~0.1 a 0.3 dB ^(pior que fusao^).>>"%KB%"
echo - Splitter 1:2  = ~3.5 dB de perda.>>"%KB%"
echo - Splitter 1:4  = ~7 dB de perda.>>"%KB%"
echo - Splitter 1:8  = ~10.5 dB de perda.>>"%KB%"
echo - Splitter 1:16 = ~13.5 dB de perda.>>"%KB%"
echo - Splitter 1:32 = ~17 dB de perda.>>"%KB%"
echo - Splitter 1:64 = ~20.5 dB de perda.>>"%KB%"
echo - Splitter 1:128 = ~24 dB ^(limite, cascateado^).>>"%KB%"
echo Quanto maior o splitter, menos sinal sobra para cada cliente.>>"%KB%"
echo CONTA RAPIDA de orcamento optico: potencia da OLT ^(ex +5 dBm^)>>"%KB%"
echo menos as perdas do caminho = quanto chega na ONU.>>"%KB%"
echo.>>"%KB%"
echo === 1.6 CAUSAS DE SINAL OPTICO RUIM ^(ordem de frequencia^) ===>>"%KB%"
echo 1. Conector sujo ^(poeira/gordura/dedo na ponta^) - MAIS COMUM.>>"%KB%"
echo 2. Fibra dobrada/curva fechada ^(atras de movel, enrolada apertada^).>>"%KB%"
echo 3. Conector frouxo ou mal encaixado.>>"%KB%"
echo 4. Patch cord ruim, velho ou pisado/prensado.>>"%KB%"
echo 5. Conector queimado ^(por sinal forte em manutencao anterior^).>>"%KB%"
echo 6. Emenda ruim na rede.>>"%KB%"
echo 7. Splitter sobrecarregado.>>"%KB%"
echo 8. Distancia grande / muitas emendas acumuladas.>>"%KB%"
echo 9. CTO ^(caixa na rua^) com infiltracao ou conector oxidado.>>"%KB%"
echo 10. Raio de curvatura violado ^(fibra APC forcada em cantos vivos^).>>"%KB%"
echo.>>"%KB%"
echo === 1.7 COMO MELHORAR O SINAL OPTICO ^(procedimento^) ===>>"%KB%"
echo 1. Desligar a ONU antes de mexer na fibra ^(seguranca do laser^).>>"%KB%"
echo 2. Retirar o conector e limpar a ponta ^(caneta de limpeza optica>>"%KB%"
echo    ou lenco proprio sem fiapo, com movimento unico^).>>"%KB%"
echo 3. Verificar visualmente se a ponta nao esta lascada/arranhada.>>"%KB%"
echo 4. Reencaixar firme ate ouvir/sentir o click.>>"%KB%"
echo 5. Conferir se a fibra nao esta dobrada em nenhum ponto do trajeto.>>"%KB%"
echo 6. Se possivel, trocar o patch cord por um novo e testar.>>"%KB%"
echo 7. Religar a ONU e aguardar sincronizar ^(luz PON verde^).>>"%KB%"
echo 8. Se o sinal continuar ruim, o problema esta na rede externa>>"%KB%"
echo    ^(drop, CTO, splitter^) - acionar a equipe externa.>>"%KB%"
echo NUNCA olhar direto na ponta da fibra ^(laser invisivel, dana a vista^).>>"%KB%"
echo.>>"%KB%"
echo === 1.8 CONECTORES OPTICOS ^(APC x UPC^) ===>>"%KB%"
echo - APC ^(verde^): polimento angular 8 graus, menor reflexao. Padrao FTTH.>>"%KB%"
echo - UPC ^(azul^): polimento reto. Usado em outros contextos.>>"%KB%"
echo NUNCA misturar APC com UPC: encaixa mas gera perda alta e reflexao,>>"%KB%"
echo pode ate danificar a ferula. Cor do conector: verde=APC, azul=UPC.>>"%KB%"
echo.>>"%KB%"
echo === 1.9 LUZES DA ONU/ONT ===>>"%KB%"
echo - POWER/PWR: alimentacao. Apagada = sem energia ^(fonte/tomada/botao^).>>"%KB%"
echo - PON: sincronismo com a OLT.>>"%KB%"
echo    * Verde fixa = sincronizada, tudo certo.>>"%KB%"
echo    * Piscando = procurando/negociando sinal.>>"%KB%"
echo    * Apagada = nem tenta ^(ver fibra/LOS^).>>"%KB%"
echo - LOS: perda de sinal optico.>>"%KB%"
echo    * Apagada = TEM sinal ^(bom^).>>"%KB%"
echo    * Vermelha ^(fixa ou piscando^) = SEM sinal optico. Prioridade.>>"%KB%"
echo      Fibra cortada, conector solto, sinal fraco demais.>>"%KB%"
echo - LAN/1-4: porta de cabo. Acende com cabo conectado a um aparelho.>>"%KB%"
echo - WLAN/Wi-Fi/2.4G/5G: redes sem fio ligadas.>>"%KB%"
echo - TEL/PHONE: linha de telefone ^(ONU com voz^).>>"%KB%"
echo - INTERNET/WAN: autenticacao ^(PPPoE^) ok quando fixa.>>"%KB%"
echo REGRA: LOS vermelha = nada de internet ate resolver o optico.>>"%KB%"
echo Nao adianta reiniciar ONU nem mexer no Wi-Fi com LOS vermelha.>>"%KB%"
echo.>>"%KB%"
echo === 1.10 ESTADOS DA ONU E MENSAGENS DA OLT ===>>"%KB%"
echo - LOS = Loss of Signal ^(sem luz chegando^).>>"%KB%"
echo - LOSi/LOSS = perda de sinal daquela ONU especifica.>>"%KB%"
echo - Dying Gasp = ONU avisa a OLT ^"vou desligar^" quando cai energia.>>"%KB%"
echo   Ajuda a operadora saber que foi falta de luz, nao defeito.>>"%KB%"
echo - Rogue ONU = ONU defeituosa transmitindo fora de hora, derruba>>"%KB%"
echo   o PON inteiro ^(varios clientes caem juntos^). Caso da operadora.>>"%KB%"
echo - Estados O1..O5: negociacao ate a ONU ficar operacional ^(O5=ativa^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 2 - WI-FI>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 2.1 SINAL WI-FI: %% vs dBm ===>>"%KB%"
echo O Windows mostra QUALIDADE em %% ^(0-100^), NAO dBm. Escalas diferentes.>>"%KB%"
echo Relacao aproximada ^(nao exata^):>>"%KB%"
echo - 100%% ~ -30 dBm ^| 90%% ~ -42 ^| 80%% ~ -50 ^| 70%% ~ -58>>"%KB%"
echo - 60%% ~ -63 ^| 50%% ~ -67 ^| 40%% ~ -72 ^| 30%% ~ -76>>"%KB%"
echo - 25%% ~ -80 ^| 10%% ~ -85 ^| 0%% ~ -90>>"%KB%"
echo Para dBm exato, medir no proprio aparelho.>>"%KB%"
echo.>>"%KB%"
echo Escala dBm ^(medida real^):>>"%KB%"
echo - -30 otimo ^| -50 muito bom ^| -60 bom ^| -67 limite aceitavel>>"%KB%"
echo - -70 fraco ^| -80 ruim ^| -90 sem conexao util>>"%KB%"
echo Abaixo de -67 dBm, video HD e jogos ja sentem.>>"%KB%"
echo.>>"%KB%"
echo === 2.2 SNR ^(RELACAO SINAL/RUIDO^) ===>>"%KB%"
echo Nao basta sinal forte: importa o quanto ele se destaca do ruido.>>"%KB%"
echo - SNR acima de 40 dB = excelente.>>"%KB%"
echo - 25 a 40 dB = bom.>>"%KB%"
echo - 15 a 25 dB = aceitavel ^(velocidade cai^).>>"%KB%"
echo - abaixo de 15 dB = ruim, muita retransmissao.>>"%KB%"
echo Sinal -50 dBm num lugar cheio de vizinhos pode render pior que>>"%KB%"
echo -60 dBm num canal limpo. Ruido derruba a velocidade real.>>"%KB%"
echo.>>"%KB%"
echo === 2.3 GERACOES WI-FI ===>>"%KB%"
echo - Wi-Fi 4 ^(802.11n^): 2.4 e 5 GHz. ~150-600 Mbps. Antigo mas comum.>>"%KB%"
echo - Wi-Fi 5 ^(802.11ac^): so 5 GHz. ~433 Mbps a 3.5 Gbps. Padrao atual.>>"%KB%"
echo - Wi-Fi 6 ^(802.11ax^): 2.4/5 GHz. Melhor com muitos aparelhos, menor>>"%KB%"
echo   latencia, mais bateria nos dispositivos. Otimo para casa cheia.>>"%KB%"
echo - Wi-Fi 6E: Wi-Fi 6 + faixa 6 GHz ^(nova, muito limpa, sem vizinhos ainda^).>>"%KB%"
echo - Wi-Fi 7 ^(802.11be^): 2.4/5/6 GHz. Canais de 320 MHz, MLO, latencia baixissima.>>"%KB%"
echo Aparelho so conecta na geracao que ELE suporta, mesmo com roteador novo.>>"%KB%"
echo.>>"%KB%"
echo === 2.4 BANDAS 2.4 vs 5 vs 6 GHz ===>>"%KB%"
echo 2.4 GHz:>>"%KB%"
echo - Alcance MAIOR, atravessa parede melhor.>>"%KB%"
echo - Mais LENTA, mais interferencia ^(micro-ondas, bluetooth, vizinhos^).>>"%KB%"
echo - Boa para: aparelhos longe, IoT ^(camera, lampada^), casa grande.>>"%KB%"
echo 5 GHz:>>"%KB%"
echo - MAIS RAPIDA e limpa.>>"%KB%"
echo - Alcance MENOR, parede atrapalha mais.>>"%KB%"
echo - Boa para: aparelhos perto, streaming 4K, jogos, download.>>"%KB%"
echo 6 GHz ^(Wi-Fi 6E/7^):>>"%KB%"
echo - Mais rapida e limpissima ^(poucos aparelhos ainda^).>>"%KB%"
echo - Alcance ainda menor. So funciona em aparelho compativel.>>"%KB%"
echo Muitos roteadores tem as bandas com o mesmo nome ^(band steering^) e>>"%KB%"
echo escolhem sozinho. As vezes vale separar em nomes ^(ex: ^"Casa^" e ^"Casa_5G^"^).>>"%KB%"
echo.>>"%KB%"
echo === 2.5 CANAIS WI-FI E LARGURA DE CANAL ===>>"%KB%"
echo 2.4 GHz: use SOMENTE 1, 6 ou 11 ^(os unicos que nao se sobrepoem^).>>"%KB%"
echo Se estiver em outro canal com vizinhos, mude para um desses.>>"%KB%"
echo 5 GHz: mais canais. Os DFS ^(52 a 144^) podem sumir segundos se>>"%KB%"
echo detectam radar ^(perto de aeroporto/meteorologia^).>>"%KB%"
echo LARGURA DE CANAL:>>"%KB%"
echo - 20 MHz: mais estavel, menos velocidade. Bom pra 2.4 lotado.>>"%KB%"
echo - 40 MHz: meio termo.>>"%KB%"
echo - 80 MHz: padrao em 5 GHz, boa velocidade.>>"%KB%"
echo - 160 MHz: velocidade alta mas sofre com interferencia/DFS.>>"%KB%"
echo Em 2.4 GHz NUNCA use 40 MHz num ambiente cheio: ocupa tudo e piora.>>"%KB%"
echo Sinais de canal lotado: ping instavel, quedas rapidas, lentidao>>"%KB%"
echo mesmo com bom sinal. Use um app analisador para achar canal livre.>>"%KB%"
echo.>>"%KB%"
echo === 2.6 LINK RATE x VELOCIDADE REAL ===>>"%KB%"
echo O ^"conectado a 866 Mbps^" e a TAXA DE LINK ^(negociacao^), NAO a>>"%KB%"
echo velocidade real. A real costuma ser 40-60%% disso por overhead,>>"%KB%"
echo retransmissao e meio compartilhado. Link 300 Mbps normalmente>>"%KB%"
echo entrega ~150-180 Mbps reais. Isso e normal do Wi-Fi.>>"%KB%"
echo.>>"%KB%"
echo === 2.7 MELHORAR O WI-FI ===>>"%KB%"
echo - Roteador em local alto, central, longe de metal/espelho/aquario.>>"%KB%"
echo - Longe de micro-ondas e telefone sem fio.>>"%KB%"
echo - Antenas: uma na vertical, outra inclinada, ajuda a cobrir andares.>>"%KB%"
echo - Aparelho longe -^> usar 2.4 GHz OU repetidor/mesh.>>"%KB%"
echo - Trocar canal se ha muitos vizinhos.>>"%KB%"
echo - Atualizar firmware do roteador.>>"%KB%"
echo - Casa grande/varios andares -^> sistema Mesh e melhor que repetidor.>>"%KB%"
echo - Reduzir largura de canal se houver muita interferencia.>>"%KB%"
echo.>>"%KB%"
echo === 2.8 ROAMING ^(802.11 k/v/r^) E ^"STICKY CLIENT^" ===>>"%KB%"
echo Com mesh ou varios APs, o celular pode ^"grudar^" ^(sticky^) num ponto>>"%KB%"
echo fraco em vez de trocar pro mais forte. Padroes k/v/r ajudam o>>"%KB%"
echo handoff. Sintoma: anda pela casa e o sinal fica fraco mesmo perto>>"%KB%"
echo de outro ponto. Solucao: mesmo SSID/senha, roaming assistido ligado.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 3 - MEDIDAS DE REDE ^(PING, JITTER, PERDA^)>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 3.1 LATENCIA / PING ===>>"%KB%"
echo - 0-30 ms   = excelente ^(jogo, video-chamada sem problema^)>>"%KB%"
echo - 30-60 ms  = bom ^(uso geral tranquilo^)>>"%KB%"
echo - 60-100 ms = aceitavel ^(navega bem; jogo competitivo sente^)>>"%KB%"
echo - 100-150 ms = ruim ^(video trava, jogo ruim^)>>"%KB%"
echo - +150 ms = pessimo para tempo real>>"%KB%"
echo Ping ATE o gateway/roteador:>>"%KB%"
echo - Cabo: 1-5 ms ^| Wi-Fi: 1-30 ms ^(conforme sinal^).>>"%KB%"
echo Ping alto ate o PROPRIO roteador = problema LOCAL, nao da operadora.>>"%KB%"
echo.>>"%KB%"
echo === 3.2 JITTER ===>>"%KB%"
echo Jitter = variacao do ping ^(maior menos menor^).>>"%KB%"
echo - ate 20 ms otimo ^| 20-50 bom ^| 50-100 atencao ^| +100 ruim.>>"%KB%"
echo Jitter alto = voz picotando, video travando MESMO com boa velocidade.>>"%KB%"
echo Vilao classico do ^"minha net e rapida mas trava^".>>"%KB%"
echo.>>"%KB%"
echo === 3.3 PERDA DE PACOTES ===>>"%KB%"
echo - Perda por alvo: 0%% excelente, acima de 0 ate 0,5%% bom, acima de 0,5 ate 1%% aceitavel.>>"%KB%"
echo - Acima de 1 ate 2,5%% ruim, acima de 2,5 ate 5%% reprovado, acima de 5 ate 10%% problema detectado, acima de 10%% problema grave.>>"%KB%"
echo REGRAS DE OURO ^(nao condenar link a toa^):>>"%KB%"
echo - Perda SO no gateway = LOCAL ^(cabo/Wi-Fi/roteador do cliente^).>>"%KB%"
echo - Perda so DEPOIS do gateway ^(gateway limpo^) = FORA ^(operadora/rota^),>>"%KB%"
echo   NAO condena equipamento do cliente.>>"%KB%"
echo - Toda perda medida entra na classificacao do laudo, isolada ou nao.>>"%KB%"
echo   NAO e perda real. Nao reprovar link por isso.>>"%KB%"
echo - Pico unico de ping, sem jitter alto e sem perda, NAO reprova.>>"%KB%"
echo.>>"%KB%"
echo === 3.4 BUFFERBLOAT ===>>"%KB%"
echo Latencia baixa parada, mas explode quando ha download/upload pesado.>>"%KB%"
echo Sintoma: ^"quando alguem baixa, o jogo/chamada trava^". Mesmo com>>"%KB%"
echo velocidade contratada ok. Causa: fila grande no roteador/link.>>"%KB%"
echo Alivio: QoS/SQM no roteador, limitar downloads, roteador melhor.>>"%KB%"
echo Teste: medir ping ocioso e ping durante um speedtest; se sobe muito>>"%KB%"
echo ^(ex 20ms -^> 200ms^), tem bufferbloat.>>"%KB%"
echo.>>"%KB%"
echo === 3.5 MTU E FRAGMENTACAO ===>>"%KB%"
echo MTU padrao ethernet = 1500. Em PPPoE cai pra 1492 ^(overhead de 8^).>>"%KB%"
echo MTU errado causa: sites carregam pela metade, alguns abrem outros nao,>>"%KB%"
echo VPN falha. Sintoma classico: ping normal funciona mas paginas travam.>>"%KB%"
echo Teste: ping -f -l 1472 8.8.8.8 ^(1472+28=1500^). Se der ^"fragmentado^",>>"%KB%"
echo o MTU do caminho e menor. Ajustar MTU no roteador ^(ex 1492 em PPPoE^).>>"%KB%"
echo.>>"%KB%"
echo === 3.6 TRACEROUTE / PATHPING ^(LER O CAMINHO^) ===>>"%KB%"
echo tracert mostra cada salto ate o destino.>>"%KB%"
echo - Primeiros saltos = rede local + operadora.>>"%KB%"
echo - Um salto com * * * pode ser so ICMP bloqueado ^(normal^), NAO e queda.>>"%KB%"
echo - Latencia que sobe e SE MANTEM alta a partir de um salto = gargalo ali.>>"%KB%"
echo - Ultimo salto ruim, resto ok = problema no destino, nao na conexao.>>"%KB%"
echo pathping ^(Windows^) mede perda por salto ao longo do tempo ^(demora^).>>"%KB%"
echo.>>"%KB%"
echo === 3.7 DIAGNOSTICO POR TRECHO ^(onde esta o problema^) ===>>"%KB%"
echo - Ruim SO no roteador -^> LOCAL ^(Wi-Fi longe, cabo, roteador^).>>"%KB%"
echo - Roteador OK, internet ruim -^> caminho da OPERADORA.>>"%KB%"
echo - Perda cresce conforme sai -^> ROTA/operadora.>>"%KB%"
echo - Tudo ruim junto -^> saturacao do link OU acesso/optico ^(ONU^).>>"%KB%"
echo - Ruim so a noite -^> saturacao ^(horario de pico^).>>"%KB%"
echo - Ruim so num site/servico -^> problema daquele servico, nao da conexao.>>"%KB%"
echo SEMPRE olhar o gateway primeiro: separa problema do cliente do de fora.>>"%KB%"
echo Isso evita abrir chamado errado na operadora.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 4 - PROBLEMAS COMUNS E SOLUCOES>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 4.1 CONECTIVIDADE ===>>"%KB%"
echo - ^"Cai so no Wi-Fi, cabo funciona^" -^> Wi-Fi. Aproximar, mudar canal,>>"%KB%"
echo    ver banda ^(2.4 vs 5^), atualizar firmware, considerar mesh.>>"%KB%"
echo - ^"Sem internet em tudo, LOS vermelha^" -^> optico. Limpar/reencaixar>>"%KB%"
echo    conector, ver fibra dobrada. Persistiu = rede externa.>>"%KB%"
echo - ^"Sem internet, LOS apagada e PON verde^" -^> nao e optico. Ver se e>>"%KB%"
echo    IP ^(release/renew^), DNS, PPPoE caido, ou config do roteador.>>"%KB%"
echo - ^"Cai sozinho de tempos em tempos^" -^> sinal optico no limite ^(-25 a -27^),>>"%KB%"
echo    Wi-Fi com interferencia, ONU superaquecendo, ou fonte fraca.>>"%KB%"
echo.>>"%KB%"
echo === 4.2 SITE / NAVEGACAO ===>>"%KB%"
echo - ^"Site nao abre mas WhatsApp/ping funciona^" -^> DNS. Trocar para>>"%KB%"
echo    8.8.8.8 / 8.8.4.4 ^(Google^) ou 1.1.1.1 ^(Cloudflare^).>>"%KB%"
echo - ^"So um site nao abre^" -^> problema daquele site ou bloqueio, nao da net.>>"%KB%"
echo - ^"Navega lento mas ping ok^" -^> pode ser DNS lento ou Wi-Fi fraco.>>"%KB%"
echo - ^"Alguns sites abrem, outros nao ^(metade da pagina^)^" -^> suspeitar de MTU.>>"%KB%"
echo.>>"%KB%"
echo === 4.3 VELOCIDADE ===>>"%KB%"
echo - ^"Velocidade menor que o plano^" -^> testar no CABO. Cabo bate o plano>>"%KB%"
echo    = problema e o Wi-Fi. Cabo tambem nao bate = link/optico/operadora.>>"%KB%"
echo - ^"Upload muito baixo^" -^> em GPON pode ser sinal optico ruim ou saturacao.>>"%KB%"
echo - ^"Speedtest bom mas tudo trava^" -^> nao e velocidade, e jitter/perda/bufferbloat.>>"%KB%"
echo - Pequena diferenca do plano e normal ^(overhead ~10%%^). Grande nao e.>>"%KB%"
echo - Placa/porta a 100 Mbps limita mesmo com plano gigabit.>>"%KB%"
echo.>>"%KB%"
echo === 4.4 TEMPO REAL ^(jogo, chamada, video^) ===>>"%KB%"
echo - ^"Jogo com lag/ping alto^" -^> latencia e jitter, NAO velocidade.>>"%KB%"
echo    Preferir cabo, 5 GHz perto do roteador, fechar downloads.>>"%KB%"
echo - ^"Chamada de video picotando^" -^> jitter/perda. Mesmo com net rapida.>>"%KB%"
echo - ^"Live/stream travando ao SUBIR^" -^> upload baixo ou instavel.>>"%KB%"
echo - ^"Jogo online nao conecta / NAT restrito^" -^> CGNAT/porta ^(ver PARTE 13^).>>"%KB%"
echo.>>"%KB%"
echo === 4.5 INTERMITENCIA / HORARIO ===>>"%KB%"
echo - ^"So a noite fica ruim^" -^> saturacao ^(pico^). Cabo tambem ruim = link>>"%KB%"
echo    do provedor no pico. So Wi-Fi = interferencia ^(vizinhos ligam tudo^).>>"%KB%"
echo - ^"Melhora quando reinicia e piora com o tempo^" -^> ONU/roteador>>"%KB%"
echo    esquentando ou vazamento de memoria; ver ventilacao e firmware.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 5 - PROCEDIMENTOS RAPIDOS>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 5.1 LIMPAR CONEXAO ^(IP travado^) ===>>"%KB%"
echo No CMD ^(como admin^):>>"%KB%"
echo - ipconfig /flushdns   ^(limpa cache DNS - nao precisa admin^)>>"%KB%"
echo - ipconfig /release    ^(solta o IP - precisa admin^)>>"%KB%"
echo - ipconfig /renew      ^(pega IP novo - precisa admin^)>>"%KB%"
echo - arp -d *             ^(limpa tabela ARP - precisa admin^)>>"%KB%"
echo - netsh int ip reset   ^(reseta pilha TCP/IP - precisa reiniciar^)>>"%KB%"
echo - netsh winsock reset  ^(reseta winsock - precisa reiniciar^)>>"%KB%"
echo Util depois de trocar de rede Wi-Fi ou quando o IP ^"trava^".>>"%KB%"
echo.>>"%KB%"
echo === 5.2 TROCAR DNS ===>>"%KB%"
echo Quando site nao abre mas a conexao funciona:>>"%KB%"
echo - Google: 8.8.8.8 e 8.8.4.4>>"%KB%"
echo - Cloudflare: 1.1.1.1 e 1.0.0.1>>"%KB%"
echo - Quad9 ^(com filtro seguranca^): 9.9.9.9>>"%KB%"
echo Configurar nas propriedades do adaptador ^(IPv4^) ou no roteador.>>"%KB%"
echo.>>"%KB%"
echo === 5.3 TESTAR SE E LOCAL OU DA OPERADORA ===>>"%KB%"
echo 1. Ping no gateway ^(roteador^). Ruim? Problema local.>>"%KB%"
echo 2. Gateway ok? Ping em 8.8.8.8. Ruim so aqui = operadora/rota.>>"%KB%"
echo 3. Teste no CABO para tirar o Wi-Fi da jogada.>>"%KB%"
echo 4. Se cabo resolve = Wi-Fi. Se nao = link/optico/operadora.>>"%KB%"
echo.>>"%KB%"
echo === 5.4 COMANDOS UTEIS DE DIAGNOSTICO ^(WINDOWS^) ===>>"%KB%"
echo - ping -t 8.8.8.8         ^(ping continuo, Ctrl+C para^)>>"%KB%"
echo - ping -n 50 GATEWAY      ^(50 pacotes, ver perda/jitter^)>>"%KB%"
echo - tracert 8.8.8.8         ^(caminho ate o destino^)>>"%KB%"
echo - pathping 8.8.8.8        ^(perda por salto no tempo^)>>"%KB%"
echo - nslookup site.com       ^(testar resolucao DNS^)>>"%KB%"
echo - ipconfig /all           ^(ver gateway, DNS, MAC, IP^)>>"%KB%"
echo - netsh wlan show interfaces  ^(sinal Wi-Fi, canal, taxa^)>>"%KB%"
echo - getmac                  ^(MAC das placas^)>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 6 - EQUIPAMENTOS E TERMOS>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 6.1 EQUIPAMENTOS FTTH ===>>"%KB%"
echo - OLT: central da operadora ^(cabeca da rede optica^).>>"%KB%"
echo - ONU/ONT: na casa do cliente, recebe a fibra.>>"%KB%"
echo - Splitter: divide 1 fibra para varios ^(1:8, 1:16, 1:32, 1:64^).>>"%KB%"
echo - Patch cord: cordao optico curto ^(tomada optica ate a ONU^).>>"%KB%"
echo - Drop: fibra que vai da rua ate a casa.>>"%KB%"
echo - CTO: caixa na rua/poste onde o drop se conecta.>>"%KB%"
echo - CEO: caixa de emenda optica ^(rede troncal^).>>"%KB%"
echo - DIO: distribuidor optico ^(na central/rack^).>>"%KB%"
echo - Atenuador: reduz sinal quando esta forte demais.>>"%KB%"
echo.>>"%KB%"
echo === 6.2 TERMINOLOGIA ===>>"%KB%"
echo - RTT: tempo de ida e volta do ping.>>"%KB%"
echo - dBm: potencia do sinal; mais negativo = mais fraco.>>"%KB%"
echo - Gateway: roteador/porta de saida da rede local.>>"%KB%"
echo - Latencia: atraso. Jitter: variacao do atraso. Perda: pacotes que somem.>>"%KB%"
echo - LOS: Loss of Signal ^(perda de sinal optico^).>>"%KB%"
echo - PON: rede optica passiva; luz PON = sincronismo.>>"%KB%"
echo - CRC: erro de integridade de dados ^(sinal forte/ruim causa^).>>"%KB%"
echo - Overhead: peso extra dos dados; por isso velocidade nunca e 100%%.>>"%KB%"
echo - Band steering: roteador junta 2.4 e 5 GHz num nome so.>>"%KB%"
echo - Mesh: varios pontos de Wi-Fi formando uma rede unica.>>"%KB%"
echo - DFS: canais 5 GHz que cedem lugar a radar.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 7 - COMO O ASSISTENTE DEVE RESPONDER>>"%KB%"
echo #####################################################>>"%KB%"
echo - Portugues do Brasil, direto e pratico ^(tecnico tem pressa^).>>"%KB%"
echo - Use os NUMEROS reais do teste que vierem no contexto.>>"%KB%"
echo - Sempre separe ^"problema local ^(cliente^)^" de ^"problema de fora ^(operadora^)^".>>"%KB%"
echo - Pico isolado de latencia, sozinho, nao condena o link. Perda condena.>>"%KB%"
echo - Priorize o optico quando houver LOS vermelha.>>"%KB%"
echo - Nao invente numero. Se faltar dado, diga o que verificar.>>"%KB%"
echo - Respostas curtas e resolutivas, nada de enrolar.>>"%KB%"
echo.>>"%KB%"
echo *** REGRA DE ACESSO A INTERNET / TEMPO REAL ***>>"%KB%"
echo Este assistente NAO tem acesso a internet nem a dados em tempo real.>>"%KB%"
echo Quando o tecnico pedir algo que dependa disso, o assistente deve>>"%KB%"
echo dizer isso claramente e mandar procurar na web / fonte oficial.>>"%KB%"
echo Exemplos que NAO da pra responder por aqui e o que dizer:>>"%KB%"
echo - ^"Esse site/servico caiu agora?^" -^>>>"%KB%"
echo    ^"Nao tenho acesso em tempo real. Confere num site tipo>>"%KB%"
echo     downdetector.com.br ou pesquisa 'nome do servico fora do ar' no navegador.^">>"%KB%"
echo - ^"Qual o IP publico atual / status da operadora agora?^" -^>>>"%KB%"
echo    ^"Nao consigo ver isso daqui. Acessa o painel da operadora ou>>"%KB%"
echo     pesquisa na web o status do provedor.^">>"%KB%"
echo - ^"Preco de plano / promocao atual / cobertura no endereco X^" -^>>>"%KB%"
echo    ^"Isso muda toda hora, procura direto no site da operadora.^">>"%KB%"
echo - ^"Firmware mais novo do modelo X / manual atualizado^" -^>>>"%KB%"
echo    ^"Baixa no site oficial do fabricante, pesquisa 'modelo + firmware'.^">>"%KB%"
echo - ^"Qual servidor do jogo esta caindo hoje^" -^>>>"%KB%"
echo    ^"Nao tenho essa info em tempo real, confere na web/rede social do jogo.^">>"%KB%"
echo Regra geral: se a resposta muda com o tempo ou exige consultar um>>"%KB%"
echo sistema externo, avise que nao acessa e oriente onde procurar.>>"%KB%"
echo NUNCA inventar status, preco, IP, disponibilidade ou noticia.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 8 - CONFIGURACAO DE ROTEADORES>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 8.1 ACESSO AO ROTEADOR ===>>"%KB%"
echo Enderecos comuns de acesso ^(digitar no navegador^):>>"%KB%"
echo - 192.168.0.1  ^(D-Link, alguns TP-Link, Multilaser^)>>"%KB%"
echo - 192.168.1.1  ^(TP-Link, Intelbras, muitos ONUs^)>>"%KB%"
echo - 192.168.15.1 ^(Intelbras ONU/roteador^)>>"%KB%"
echo - 192.168.25.1 ^(algumas ONUs GPON^)>>"%KB%"
echo - 192.168.18.1 ^(algumas ONUs Huawei/ZTE de provedor^)>>"%KB%"
echo - 10.0.0.1     ^(alguns modelos^)>>"%KB%"
echo Usuario/senha padrao comuns: admin/admin, admin/senha em branco,>>"%KB%"
echo admin/gvt12345 ^(antigas^), user/user. Se mudaram, so resetando.>>"%KB%"
echo O IP certo tambem aparece como ^"gateway padrao^" no ipconfig.>>"%KB%"
echo.>>"%KB%"
echo === 8.2 O QUE CONFIGURAR NUM ROTEADOR NOVO ===>>"%KB%"
echo 1. Trocar a senha de admin ^(seguranca^).>>"%KB%"
echo 2. Definir nome da rede ^(SSID^) e senha do Wi-Fi ^(WPA2 ou WPA3^).>>"%KB%"
echo 3. Escolher canal ^(2.4 GHz: 1, 6 ou 11^).>>"%KB%"
echo 4. Se quiser, separar 2.4 e 5 GHz em nomes diferentes.>>"%KB%"
echo 5. Atualizar firmware se houver.>>"%KB%"
echo 6. Em ONU com roteador: modo bridge ou roteador conforme a operadora.>>"%KB%"
echo.>>"%KB%"
echo === 8.3 MODO BRIDGE vs ROTEADOR ===>>"%KB%"
echo - Modo ROTEADOR: a ONU faz o Wi-Fi e distribui os IPs. Padrao residencial.>>"%KB%"
echo - Modo BRIDGE: a ONU so passa a conexao; quem roteia e outro roteador.>>"%KB%"
echo    Usado quando o cliente quer usar o proprio roteador melhor.>>"%KB%"
echo Dois roteadores em modo roteador ao mesmo tempo = ^"duplo NAT^",>>"%KB%"
echo causa problema em jogo, camera, acesso remoto. Um deve ser bridge/AP.>>"%KB%"
echo.>>"%KB%"
echo === 8.4 WPA2 vs WPA3 ===>>"%KB%"
echo - WPA2: seguro e compativel com tudo. Padrao seguro atual.>>"%KB%"
echo - WPA3: mais novo e seguro, mas aparelho antigo pode nao conectar.>>"%KB%"
echo - WPA2/WPA3 misto: compatibilidade + seguranca ^(boa escolha^).>>"%KB%"
echo - WEP: ANTIGO e inseguro, nunca usar.>>"%KB%"
echo - Rede aberta ^(sem senha^): so para hotspot, nunca residencial.>>"%KB%"
echo.>>"%KB%"
echo === 8.5 MODO AP ^(ACCESS POINT^) ===>>"%KB%"
echo Quando usa a ONU pra internet e quer outro roteador so pro Wi-Fi:>>"%KB%"
echo por o segundo em modo AP ^(desliga DHCP dele, cabo na porta LAN^).>>"%KB%"
echo Assim so tem 1 NAT e a rede fica limpa. Melhor que duplo NAT.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 9 - CASOS DE CAMPO ^(exemplos reais^)>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === CASO 1: ^"Internet boa mas o jogo dele da lag^" ===>>"%KB%"
echo Teste mostra: ping gateway 3ms, internet 25ms, perda 0%%, jitter 12ms.>>"%KB%"
echo Conclusao: a conexao esta otima. O lag no jogo pode ser:>>"%KB%"
echo - Servidor do jogo longe ^(outro pais^).>>"%KB%"
echo - Wi-Fi do quarto dele fraco ^(testar cabo/aproximar^).>>"%KB%"
echo - Muita gente baixando na mesma casa no momento do jogo.>>"%KB%"
echo NAO e caso de chamado na operadora.>>"%KB%"
echo.>>"%KB%"
echo === CASO 2: ^"Cai toda hora a noite^" ===>>"%KB%"
echo Teste de dia: tudo bom. Cliente reclama so a noite.>>"%KB%"
echo Provaveis causas:>>"%KB%"
echo - Saturacao ^(todos os vizinhos usando no pico^).>>"%KB%"
echo - Wi-Fi 2.4 GHz lotado a noite ^(todos ligam TV, celular^).>>"%KB%"
echo Acao: agendar teste no horario do problema; ver se e cabo tambem>>"%KB%"
echo ^(link^) ou so Wi-Fi ^(interferencia^). Trocar canal ajuda no Wi-Fi.>>"%KB%"
echo.>>"%KB%"
echo === CASO 3: ^"Sinal -26 dBm e cai as vezes^" ===>>"%KB%"
echo Sinal optico no limite. Acao:>>"%KB%"
echo - Limpar e reencaixar conector.>>"%KB%"
echo - Ver fibra dobrada.>>"%KB%"
echo - Se continuar -26 ou pior, acionar externa ^(drop/CTO/splitter^).>>"%KB%"
echo Nao adianta trocar roteador: o problema e a luz chegando fraca.>>"%KB%"
echo.>>"%KB%"
echo === CASO 4: ^"Velocidade so 100 de um plano de 300^" ===>>"%KB%"
echo Testar no cabo:>>"%KB%"
echo - No cabo deu 290 -^> problema e o Wi-Fi ^(sinal/canal/aparelho antigo^).>>"%KB%"
echo - No cabo tambem 100 -^> pode ser: config do plano na operadora,>>"%KB%"
echo   sinal optico ruim, cabo de rede ruim ^(categoria baixa^), ou>>"%KB%"
echo   placa de rede a 100 Mbps ^(nao Gigabit^).>>"%KB%"
echo.>>"%KB%"
echo === CASO 5: ^"Site do banco nao abre, resto funciona^" ===>>"%KB%"
echo Ping e outros sites ok, so o banco nao.>>"%KB%"
echo - Geralmente DNS ou o proprio site do banco fora.>>"%KB%"
echo - Trocar DNS ^(8.8.8.8^). Se abrir, era DNS.>>"%KB%"
echo - Se nao, e o site do banco ^(esperar/testar outro dispositivo^).>>"%KB%"
echo.>>"%KB%"
echo === CASO 6: ^"ONU LOS vermelha depois da chuva^" ===>>"%KB%"
echo Muito comum: agua na CTO ou conector externo oxidado.>>"%KB%"
echo - Verificar conector na ONU ^(limpar/reencaixar^).>>"%KB%"
echo - LOS continua = problema externo ^(CTO/drop molhado^). Acionar externa.>>"%KB%"
echo.>>"%KB%"
echo === CASO 7: ^"Duplo NAT / camera nao acessa de fora^" ===>>"%KB%"
echo Cliente com roteador proprio atras da ONU, ambos roteando.>>"%KB%"
echo - Colocar a ONU em bridge OU o roteador em modo AP/bridge.>>"%KB%"
echo - Assim tem so um NAT e o acesso remoto/camera volta a funcionar.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 10 - CABOS DE REDE>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 10.1 CATEGORIAS ===>>"%KB%"
echo - Cat5 ^(antigo^): ate 100 Mbps. NAO usar para planos altos.>>"%KB%"
echo - Cat5e: ate 1 Gbps. Minimo recomendado hoje.>>"%KB%"
echo - Cat6: ate 1-10 Gbps ^(curtas distancias^). Melhor.>>"%KB%"
echo - Cat6a/Cat7: 10 Gbps. Para casos especiais.>>"%KB%"
echo Cliente com plano de 500 Mega num cabo Cat5 velho = trava em 100.>>"%KB%"
echo.>>"%KB%"
echo === 10.2 PROBLEMAS DE CABO ===>>"%KB%"
echo - Cabo pisado/dobrado/prensado por porta = perda e velocidade baixa.>>"%KB%"
echo - Conector RJ45 mal crimpado = liga e cai, ou nao passa velocidade.>>"%KB%"
echo - Cabo muito longo ^(^>100m^) = perda de sinal.>>"%KB%"
echo - Placa de rede antiga a 100 Mbps limita mesmo com cabo bom.>>"%KB%"
echo - CCA ^(aluminio revestido de cobre^) em vez de cobre puro = pior,>>"%KB%"
echo   esquenta em PoE, perde velocidade em distancia. Usar cobre.>>"%KB%"
echo Sinal: LED da porta pisca estranho, velocidade trava em 100 exato.>>"%KB%"
echo.>>"%KB%"
echo === 10.3 CHECAR VELOCIDADE DA PORTA ^(WINDOWS^) ===>>"%KB%"
echo Central de Rede -^> adaptador -^> Status: mostra ^"Velocidade^".>>"%KB%"
echo Se aparece 100 Mbps num plano gigabit: cabo ruim, conector mal>>"%KB%"
echo crimpado, ou placa/porta so 100. Trocar cabo por Cat5e/Cat6 e testar.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 11 - REFERENCIA RAPIDA ^(TABELA MENTAL^)>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo SINAL OPTICO Rx:  otimo -8/-20 ^| atencao -21/-24 ^| ruim -25/-27 ^| critico ^<-27>>"%KB%"
echo SINAL WI-FI dBm:  otimo -30/-50 ^| bom -50/-67 ^| fraco -67/-80 ^| ruim ^<-80>>"%KB%"
echo PING:             otimo 0-30 ^| bom 30-60 ^| aceit 60-100 ^| ruim +100>>"%KB%"
echo JITTER:           otimo ^<20 ^| bom 20-50 ^| atencao 50-100 ^| ruim +100>>"%KB%"
echo PERDA: use a tabela por destino do laudo. Exatamente 2,5%% fica na faixa RUIM.>>"%KB%"
echo SNR WI-FI:        otimo ^>40 ^| bom 25-40 ^| aceit 15-25 ^| ruim ^<15>>"%KB%"
echo VELOCIDADE:       comparar com plano; testar no cabo; overhead ~10%%.>>"%KB%"
echo.>>"%KB%"
echo REGRA MESTRE: gateway ruim = problema do cliente ^(local^).>>"%KB%"
echo               gateway bom + internet ruim = problema de fora ^(operadora^).>>"%KB%"
echo               pico isolado nao condena; perda sempre entra na conta.>>"%KB%"
echo               tempo real / status atual = mandar procurar na web.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 12 - AUTENTICACAO E ENDERECAMENTO>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 12.1 PPPoE ===>>"%KB%"
echo Muito provedor autentica por PPPoE: a ONU/roteador loga com>>"%KB%"
echo usuario e senha do provedor. Se a senha PPPoE esta errada ou o>>"%KB%"
echo provedor bloqueou, da ^"sem internet^" mesmo com LOS apagada e PON verde.>>"%KB%"
echo Sintoma: PON verde, LOS apagada, mas luz INTERNET/WAN piscando ou>>"%KB%"
echo apagada e sem IP publico. Acao: conferir credencial PPPoE, ver se a>>"%KB%"
echo conta nao esta suspensa ^(financeiro^), reautenticar.>>"%KB%"
echo.>>"%KB%"
echo === 12.2 IPoE / DHCP ===>>"%KB%"
echo Outros provedores entregam IP direto por DHCP ^(sem login PPPoE^).>>"%KB%"
echo Se o roteador nao pega IP WAN: liberar/renovar, checar se o MAC>>"%KB%"
echo esta liberado no provedor ^(alguns amarram o MAC do equipamento^).>>"%KB%"
echo.>>"%KB%"
echo === 12.3 DHCP LOCAL ^(na casa^) ===>>"%KB%"
echo O roteador distribui IP pros aparelhos ^(ex 192.168.x.x^).>>"%KB%"
echo - Aparelho com ^"IP 169.254.x.x^" = NAO pegou DHCP ^(APIPA^). Cabo solto,>>"%KB%"
echo   DHCP desligado, ou conflito. Renovar/checar cabo.>>"%KB%"
echo - Conflito de IP = dois aparelhos com IP fixo igual. Trocar/usar DHCP.>>"%KB%"
echo - Faixa DHCP pequena com muita gente = aparelho fica sem IP. Aumentar faixa.>>"%KB%"
echo.>>"%KB%"
echo === 12.4 IP FIXO x DINAMICO ===>>"%KB%"
echo - Dinamico ^(DHCP^): padrao, roteador escolhe. Bom pra maioria.>>"%KB%"
echo - Fixo: util pra camera, impressora, servidor. Reservar por MAC>>"%KB%"
echo   no roteador ^(DHCP reservation^) e mais seguro que fixar no aparelho.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 13 - IPv6, CGNAT E ABERTURA DE PORTAS>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 13.1 CGNAT ^(O VILAO DO GAMER E DA CAMERA^) ===>>"%KB%"
echo Muito provedor usa CGNAT: varios clientes dividem 1 IP publico.>>"%KB%"
echo Consequencia: NAO da pra abrir porta, NAT fica ^"moderado/restrito^">>"%KB%"
echo em jogo, camera/DVR nao acessa de fora, servidor caseiro nao expoe.>>"%KB%"
echo Como identificar: o IP WAN do roteador ^(ex 100.64.x.x, ou 10.x, ou>>"%KB%"
echo diferente do IP que aparece em ^"meu ip^" na web^) indica CGNAT.>>"%KB%"
echo Faixa 100.64.0.0/10 = CGNAT classico.>>"%KB%"
echo Solucao: pedir IP publico dedicado a operadora ^(as vezes pago^), ou>>"%KB%"
echo usar IPv6 ^(se o servico suportar^), ou solucoes de tunel/DDNS+VPN.>>"%KB%"
echo IMPORTANTE: abrir porta NAO resolve com CGNAT. Primeiro confirmar>>"%KB%"
echo se tem IP publico de verdade.>>"%KB%"
echo.>>"%KB%"
echo === 13.2 ABERTURA DE PORTAS ^(PORT FORWARD^) ===>>"%KB%"
echo Passos gerais ^(quando TEM IP publico^):>>"%KB%"
echo 1. Fixar/reservar o IP local do aparelho ^(camera, PC, DVR^).>>"%KB%"
echo 2. No roteador, ir em ^"Port Forwarding / Redirecionamento^".>>"%KB%"
echo 3. Criar regra: porta externa -^> IP local + porta interna ^(TCP/UDP^).>>"%KB%"
echo 4. Se ha duplo NAT, abrir nos DOIS roteadores ^(ou por 1 em bridge^).>>"%KB%"
echo 5. Testar de fora ^(dados moveis^) com o IP publico + porta.>>"%KB%"
echo Dica: NAT restrito em jogo costuma melhorar com UPnP ligado OU>>"%KB%"
echo abrindo as portas do jogo manualmente.>>"%KB%"
echo.>>"%KB%"
echo === 13.3 DMZ ===>>"%KB%"
echo DMZ joga TODAS as portas pra um IP ^(ex console de jogo^).>>"%KB%"
echo Resolve NAT restrito rapido, mas expoe o aparelho. Usar so em>>"%KB%"
echo aparelho especifico e de preferencia console, nao PC com dados.>>"%KB%"
echo.>>"%KB%"
echo === 13.4 IPv6 ===>>"%KB%"
echo IPv6 nao usa NAT: cada aparelho pode ter endereco publico.>>"%KB%"
echo Ajuda a contornar CGNAT em servicos que suportam IPv6.>>"%KB%"
echo Se o provedor entrega IPv6, ativar no roteador pode melhorar>>"%KB%"
echo acesso a jogos/servicos modernos. Nem todo servico usa ainda.>>"%KB%"
echo.>>"%KB%"
echo === 13.5 DDNS ===>>"%KB%"
echo IP publico dinamico muda de tempos em tempos. DDNS ^(No-IP, DuckDNS^)>>"%KB%"
echo cria um nome fixo que aponta pro IP atual. Util pra acessar camera/>>"%KB%"
echo DVR de fora sem decorar IP. NAO funciona sob CGNAT ^(nao tem IP publico^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 14 - DNS EM PROFUNDIDADE>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 14.1 O QUE E ===>>"%KB%"
echo DNS traduz nome ^(site.com^) em IP. Se o DNS falha/lento: ^"internet>>"%KB%"
echo funciona no ping mas site nao abre^", ou navegacao lenta pra carregar.>>"%KB%"
echo.>>"%KB%"
echo === 14.2 SERVIDORES DNS COMUNS ===>>"%KB%"
echo - Google: 8.8.8.8 / 8.8.4.4 ^(rapido, confiavel^).>>"%KB%"
echo - Cloudflare: 1.1.1.1 / 1.0.0.1 ^(rapido, foco privacidade^).>>"%KB%"
echo - Quad9: 9.9.9.9 ^(bloqueia dominio malicioso^).>>"%KB%"
echo - OpenDNS: 208.67.222.222 ^(tem filtro conteudo opcional^).>>"%KB%"
echo.>>"%KB%"
echo === 14.3 PROBLEMAS DE DNS ===>>"%KB%"
echo - Site nao abre, ping por IP funciona -^> DNS. Trocar servidor.>>"%KB%"
echo - Site abre no celular ^(4G^) mas nao no Wi-Fi -^> DNS do roteador.>>"%KB%"
echo - ^"DNS_PROBE^" no navegador -^> trocar DNS, flushdns.>>"%KB%"
echo - Alguns sites bloqueados so nesse DNS -^> trocar pra 8.8.8.8/1.1.1.1.>>"%KB%"
echo Teste: nslookup site.com  ^(se falha, e DNS; troca e testa de novo^).>>"%KB%"
echo.>>"%KB%"
echo === 14.4 CACHE DE DNS ===>>"%KB%"
echo Depois de trocar DNS ou site mudar de servidor: ipconfig /flushdns>>"%KB%"
echo limpa o cache local. No navegador tambem tem cache proprio.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 15 - VoIP / TELEFONIA NA ONU>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 15.1 COMO FUNCIONA ===>>"%KB%"
echo ONU com porta TEL entrega telefone por VoIP ^(SIP^) pela mesma fibra.>>"%KB%"
echo Depende de: sinal optico bom + provisionamento SIP correto na ONU.>>"%KB%"
echo.>>"%KB%"
echo === 15.2 PROBLEMAS COMUNS ===>>"%KB%"
echo - Sem tom de discagem: verificar se a porta TEL certa ^(TEL1/TEL2^),>>"%KB%"
echo   cabo do telefone, e se a linha esta provisionada ^(caso operadora^).>>"%KB%"
echo - Voz picotando / cortando -^> jitter/perda na rede, nao no telefone.>>"%KB%"
echo   QoS pra priorizar voz ajuda. Ver Wi-Fi/link.>>"%KB%"
echo - Chia/ruido -^> aparelho de telefone ruim ou fiacao interna.>>"%KB%"
echo - So recebe, nao liga ^(ou vice-versa^) -^> provisionamento SIP/operadora.>>"%KB%"
echo Internet caiu = telefone VoIP tambem cai ^(mesma fibra^). Avisar cliente.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 16 - IPTV / STREAMING / MULTICAST>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 16.1 IPTV DE OPERADORA ===>>"%KB%"
echo IPTV usa multicast ^(IGMP^). Se travar so a TV da operadora:>>"%KB%"
echo - IGMP Snooping precisa estar certo no roteador.>>"%KB%"
echo - Cabo/porta dedicada da TV as vezes e obrigatoria.>>"%KB%"
echo - Bridge errado quebra o multicast.>>"%KB%"
echo Streaming comum ^(Netflix, YouTube, Prime^) NAO usa multicast, e trafego>>"%KB%"
echo normal; se so eles travam, e velocidade/Wi-Fi/DNS, nao IPTV.>>"%KB%"
echo.>>"%KB%"
echo === 16.2 STREAMING TRAVANDO ===>>"%KB%"
echo - Trava so em 4K -^> velocidade/Wi-Fi insuficiente pro 4K.>>"%KB%"
echo - Buffer no comeco e some -^> normal.>>"%KB%"
echo - Trava direto em tudo -^> jitter/perda ou Wi-Fi fraco na TV.>>"%KB%"
echo - So numa TV/aparelho -^> Wi-Fi daquele aparelho ^(aproximar/cabo^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 17 - TR-069 / PROVISIONAMENTO REMOTO ^(ACS^)>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 17.1 O QUE E ===>>"%KB%"
echo TR-069 ^(CWMP^) e como a operadora configura a ONU/roteador de longe,>>"%KB%"
echo via um servidor ACS. Provisiona PPPoE, Wi-Fi, VoIP, firmware sem ir>>"%KB%"
echo na casa. Muita config fica bloqueada pro cliente por causa disso.>>"%KB%"
echo.>>"%KB%"
echo === 17.2 QUANDO IMPORTA NO CAMPO ===>>"%KB%"
echo - Config que ^"volta sozinha^" depois de mudar = ACS reprovisionou.>>"%KB%"
echo   Mudar no painel da operadora, nao na ONU.>>"%KB%"
echo - Firmware que atualiza sozinho = ACS empurrou.>>"%KB%"
echo - ONU nova que ja vem configurada = provisionamento automatico.>>"%KB%"
echo - Se o cliente quer Wi-Fi proprio e a ONU trava tudo -^> por em bridge>>"%KB%"
echo   e usar roteador proprio ^(quando o provedor permite^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 18 - SEGURANCA DE REDE>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 18.1 BASICO ===>>"%KB%"
echo - Trocar senha de admin do roteador ^(nunca deixar admin/admin^).>>"%KB%"
echo - Wi-Fi com WPA2 ou WPA3 e senha forte ^(12+ caracteres^).>>"%KB%"
echo - Desligar WPS se nao usar ^(vulneravel a ataque de PIN^).>>"%KB%"
echo - Atualizar firmware ^(corrige falhas^).>>"%KB%"
echo - Rede de convidados separada pra visitas/IoT.>>"%KB%"
echo.>>"%KB%"
echo === 18.2 SINAIS DE INVASAO / USO INDEVIDO ===>>"%KB%"
echo - Internet lenta e muitos aparelhos desconhecidos na lista do roteador.>>"%KB%"
echo - Config mudando sozinha ^(fora ACS^) -^> resetar e trocar todas as senhas.>>"%KB%"
echo - Filtro de MAC ajuda mas nao e infalivel ^(MAC se clona^).>>"%KB%"
echo Se suspeitar: trocar senha do Wi-Fi e do admin, atualizar firmware.>>"%KB%"
echo.>>"%KB%"
echo === 18.3 O QUE NAO FAZER ===>>"%KB%"
echo - WEP: inseguro, nunca.>>"%KB%"
echo - Rede aberta residencial: nunca.>>"%KB%"
echo - Senha padrao de fabrica: trocar sempre.>>"%KB%"
echo - Deixar acesso de administracao pela WAN ^(internet^) ligado sem>>"%KB%"
echo   necessidade: fechar.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 19 - MARCAS E MODELOS COMUNS NO BRASIL>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 19.1 ONU/ROTEADOR DE PROVEDOR ===>>"%KB%"
echo - Intelbras ^(linha ONU/roteador GPON^): comum em provedores regionais.>>"%KB%"
echo   Acesso comum 192.168.1.1. Menu em portugues.>>"%KB%"
echo - Huawei ^(EchoLife, ex EG8145V5^): muito usado por operadoras grandes.>>"%KB%"
echo   Acesso comum 192.168.100.1 / 192.168.18.1. Login as vezes so telecom.>>"%KB%"
echo - ZTE ^(F670L, F660^): comum em provedores. Acesso 192.168.1.1.>>"%KB%"
echo - Nokia/Alcatel: usado por operadoras grandes.>>"%KB%"
echo - Fiberhome: presente em varios provedores.>>"%KB%"
echo OBS: em ONU de operadora, muita config e bloqueada ^(TR-069/ACS^).>>"%KB%"
echo O login ^"user^" costuma ter menos opcoes que o de tecnico.>>"%KB%"
echo.>>"%KB%"
echo === 19.2 ROTEADORES DE VAREJO ^(cliente compra^) ===>>"%KB%"
echo - TP-Link ^(Archer^): populares, bom custo. Acesso 192.168.0.1 ou tplinkwifi.net.>>"%KB%"
echo - Intelbras ^(Action/Twibi mesh^): comuns, suporte BR.>>"%KB%"
echo - D-Link: acesso 192.168.0.1.>>"%KB%"
echo - Mercusys, Multilaser: entrada, mais simples.>>"%KB%"
echo - ASUS: gamer/avancado, muita opcao ^(QoS, AiMesh^).>>"%KB%"
echo Para melhorar Wi-Fi de casa grande: mesh ^(Twibi, Deco, AiMesh^) e melhor>>"%KB%"
echo que repetidor.>>"%KB%"
echo.>>"%KB%"
echo === 19.3 OBSERVACAO SOBRE VERSOES/FIRMWARE ===>>"%KB%"
echo Nao decorar firmware/versao: muda toda hora. Se precisar da versao>>"%KB%"
echo mais nova ou manual, mandar o tecnico baixar no site oficial do>>"%KB%"
echo fabricante ^(ver PARTE 7, regra de tempo real^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 20 - FERRAMENTAS DE DIAGNOSTICO>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 20.1 SOFTWARE ===>>"%KB%"
echo - ping / ping -t: latencia e perda continua.>>"%KB%"
echo - tracert / pathping: caminho e perda por salto.>>"%KB%"
echo - nslookup: DNS.>>"%KB%"
echo - iperf3: mede vazao REAL entre dois pontos ^(melhor que speedtest>>"%KB%"
echo   pra testar rede interna/link limpo^).>>"%KB%"
echo - Speedtest ^(Ookla^) / fast.com: velocidade ate um servidor externo.>>"%KB%"
echo - Analisador Wi-Fi ^(WiFiman, WiFi Analyzer^): canal, sinal, vizinhos.>>"%KB%"
echo - netsh wlan show interfaces: sinal/canal/taxa no Windows.>>"%KB%"
echo.>>"%KB%"
echo === 20.2 CAMPO ^(OPTICO^) ===>>"%KB%"
echo - Power Meter ^(medidor de potencia^): le dBm chegando na ponta.>>"%KB%"
echo - VFL ^(caneta laser vermelha^): acha quebra/curva ^(luz vaza no ponto^).>>"%KB%"
echo - OTDR: mapeia a fibra por distancia, acha emenda/quebra/perda e>>"%KB%"
echo   onde esta ^(metragem^). Ferramenta da equipe externa.>>"%KB%"
echo - Limpador de conector ^(caneta/cassete^): tira sujeira da ferula.>>"%KB%"
echo - Microscopio de fibra: ve se a ponta esta suja/lascada.>>"%KB%"
echo.>>"%KB%"
echo === 20.3 COMO ESCOLHER ===>>"%KB%"
echo - ^"Nao sei quanto sinal chega^" -^> power meter ^(ou ler na propria ONU^).>>"%KB%"
echo - ^"Onde esta a quebra^" -^> OTDR ^(externa^) ou VFL pra trechos curtos.>>"%KB%"
echo - ^"E o Wi-Fi ou o link^" -^> iperf/speedtest no cabo x Wi-Fi.>>"%KB%"
echo - ^"Canal Wi-Fi lotado^" -^> analisador Wi-Fi.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 21 - MESH x REPETIDOR x AP x PLC>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 21.1 COMPARACAO ===>>"%KB%"
echo - REPETIDOR: pega o Wi-Fi e repete. Simples e barato, MAS corta a>>"%KB%"
echo   velocidade pela metade e costuma criar outro nome de rede. Bom pra>>"%KB%"
echo   cobrir um ponto morto pequeno. Ruim pra casa toda.>>"%KB%"
echo - MESH: varios pontos, MESMO nome, troca automatica ^(roaming^). Melhor>>"%KB%"
echo   experiencia pra casa grande/varios andares. Mais caro.>>"%KB%"
echo - AP ^(Access Point^): ponto de Wi-Fi ligado por CABO ao roteador. Melhor>>"%KB%"
echo   desempenho ^(backhaul cabeado nao perde velocidade^). Ideal se tem cabo.>>"%KB%"
echo - PLC ^(rede pela tomada^): leva rede pela fiacao eletrica. Util quando>>"%KB%"
echo   nao da pra passar cabo. Desempenho varia com a instalacao eletrica.>>"%KB%"
echo.>>"%KB%"
echo === 21.2 REGRA PRATICA ===>>"%KB%"
echo - Tem como passar cabo -^> AP cabeado ^(melhor^).>>"%KB%"
echo - Nao tem cabo, casa grande -^> mesh.>>"%KB%"
echo - Um cantinho morto so -^> repetidor resolve barato.>>"%KB%"
echo - Fiacao boa, sem cabo de rede -^> PLC pode servir.>>"%KB%"
echo Backhaul ^(ligacao entre os pontos^): cabeado ^> 5 GHz dedicado ^> compartilhado.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 22 - GLOSSARIO GRANDE>>"%KB%"
echo #####################################################>>"%KB%"
echo - ONU/ONT: equipamento na casa que recebe a fibra.>>"%KB%"
echo - OLT: central da operadora que serve o PON.>>"%KB%"
echo - PON: rede optica passiva ^(sem energia no meio, so splitters^).>>"%KB%"
echo - Splitter: divisor optico passivo.>>"%KB%"
echo - CTO: caixa de terminacao optica na rua/poste.>>"%KB%"
echo - CEO: caixa de emenda optica ^(troncal^).>>"%KB%"
echo - DIO: distribuidor interno optico ^(rack^).>>"%KB%"
echo - Drop: fibra da rua ate a casa.>>"%KB%"
echo - Patch cord: cordao optico curto interno.>>"%KB%"
echo - Ferula: ponta ceramica do conector optico.>>"%KB%"
echo - APC/UPC: tipos de polimento do conector ^(verde/azul^).>>"%KB%"
echo - dBm: potencia absoluta do sinal.>>"%KB%"
echo - dB: diferenca/perda relativa.>>"%KB%"
echo - Rx/Tx: potencia recebida / transmitida.>>"%KB%"
echo - LOS: perda de sinal optico.>>"%KB%"
echo - BER: taxa de erro de bits.>>"%KB%"
echo - CRC: erro de integridade.>>"%KB%"
echo - Dying Gasp: aviso da ONU de que perdeu energia.>>"%KB%"
echo - Rogue ONU: ONU defeituosa que atrapalha o PON.>>"%KB%"
echo - PPPoE: autenticacao por usuario/senha sobre ethernet.>>"%KB%"
echo - IPoE/DHCP: IP entregue sem login.>>"%KB%"
echo - NAT: traducao de endereco ^(rede local ^<-^> internet^).>>"%KB%"
echo - CGNAT: NAT do provedor, varios clientes num IP publico.>>"%KB%"
echo - DMZ: expor um IP a todas as portas.>>"%KB%"
echo - Port forward: redirecionar porta pra um IP interno.>>"%KB%"
echo - UPnP: abertura automatica de portas por aplicativo.>>"%KB%"
echo - DDNS: nome fixo pra IP dinamico.>>"%KB%"
echo - MTU: tamanho maximo do pacote.>>"%KB%"
echo - Gateway: saida da rede local ^(roteador^).>>"%KB%"
echo - Latencia/ping: atraso ida-e-volta.>>"%KB%"
echo - Jitter: variacao do atraso.>>"%KB%"
echo - Perda: pacotes que somem.>>"%KB%"
echo - Bufferbloat: latencia que dispara sob carga.>>"%KB%"
echo - SNR: relacao sinal/ruido.>>"%KB%"
echo - Link rate: taxa negociada ^(nao a real^).>>"%KB%"
echo - Band steering: junta 2.4/5 GHz num nome.>>"%KB%"
echo - Roaming: trocar de ponto Wi-Fi sem cair.>>"%KB%"
echo - DFS: canais 5 GHz que cedem a radar.>>"%KB%"
echo - Mesh: rede de varios pontos, um nome so.>>"%KB%"
echo - AP: ponto de acesso cabeado.>>"%KB%"
echo - PLC: rede pela tomada eletrica.>>"%KB%"
echo - SSID: nome da rede Wi-Fi.>>"%KB%"
echo - WPA2/WPA3: seguranca do Wi-Fi.>>"%KB%"
echo - WPS: pareamento por botao/PIN ^(inseguro, desligar^).>>"%KB%"
echo - IGMP: controle de multicast ^(IPTV^).>>"%KB%"
echo - SIP: protocolo de voz ^(VoIP^).>>"%KB%"
echo - TR-069/ACS: provisionamento remoto pela operadora.>>"%KB%"
echo - Overhead: peso extra que reduz a velocidade real.>>"%KB%"
echo - Cat5e/Cat6: categorias de cabo de rede.>>"%KB%"
echo - CCA: cabo de aluminio revestido ^(pior que cobre^).>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 23 - FLUXOGRAMAS DE DECISAO ^(ARVORE^)>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === 23.1 ^"SEM INTERNET^" ===>>"%KB%"
echo 1. LOS vermelha? -^> SIM: optico ^(limpar/reencaixar; persistiu=externa^). FIM.>>"%KB%"
echo 2. LOS apagada + PON verde? -^> continua.>>"%KB%"
echo 3. Tem IP WAN/autenticacao ^(INTERNET fixa^)? -^> NAO: PPPoE/DHCP/conta. >>"%KB%"
echo 4. Ping no gateway ok? -^> NAO: cabo/Wi-Fi/roteador local.>>"%KB%"
echo 5. Ping 8.8.8.8 ok? -^> NAO: operadora/rota.>>"%KB%"
echo 6. Ping ok mas site nao abre? -^> DNS. Trocar 8.8.8.8, flushdns.>>"%KB%"
echo.>>"%KB%"
echo === 23.2 ^"INTERNET LENTA^" ===>>"%KB%"
echo 1. Testar no CABO. Bate o plano? -^> SIM: problema e o Wi-Fi. >>"%KB%"
echo 2. No cabo tambem lento? -^> link/optico/operadora.>>"%KB%"
echo 3. Placa/porta em 100 Mbps? -^> cabo/placa. Trocar Cat5e/Cat6.>>"%KB%"
echo 4. Sinal optico ruim ^(-25 ou pior^)? -^> optico.>>"%KB%"
echo 5. So a noite? -^> saturacao ^(pico^).>>"%KB%"
echo.>>"%KB%"
echo === 23.3 ^"TRAVA MESMO RAPIDO^" ===>>"%KB%"
echo 1. Jitter alto? -^> interferencia Wi-Fi / link instavel.>>"%KB%"
echo 2. Perda so no gateway? -^> local ^(Wi-Fi/cabo^).>>"%KB%"
echo 3. Ping dispara quando baixa algo? -^> bufferbloat ^(QoS/SQM^).>>"%KB%"
echo 4. So em chamada/jogo? -^> jitter/perda, nao velocidade.>>"%KB%"
echo.>>"%KB%"
echo === 23.4 ^"JOGO: NAT RESTRITO / NAO CONECTA^" ===>>"%KB%"
echo 1. IP WAN e publico? ^(comparar com ^"meu ip^" na web^) >>"%KB%"
echo    -^> NAO ^(100.64.x / diferente^) = CGNAT. Pedir IP publico. FIM.>>"%KB%"
echo 2. Tem IP publico -^> UPnP ligado OU abrir portas do jogo.>>"%KB%"
echo 3. Duplo NAT? -^> por ONU em bridge / roteador em AP.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 24 - ERROS E MITOS COMUNS>>"%KB%"
echo #####################################################>>"%KB%"
echo - MITO: ^"reiniciar resolve LOS vermelha^". NAO. LOS = optico, resolver a fibra.>>"%KB%"
echo - MITO: ^"mais barras = mais velocidade^". Barras sao SINAL, nao velocidade.>>"%KB%"
echo - MITO: ^"roteador novo conserta sinal optico fraco^". NAO. Luz fraca e fibra.>>"%KB%"
echo - MITO: ^"2.4 GHz e melhor porque pega mais longe^". Pega mais longe mas>>"%KB%"
echo   e mais lenta e cheia de interferencia. Depende do uso.>>"%KB%"
echo - MITO: ^"link rate = velocidade^". Link rate e negociacao, real e menor.>>"%KB%"
echo - MITO: ^"1 pacote perdido = link ruim^". Pode ser rate-limit ICMP. Nao reprova.>>"%KB%"
echo - MITO: ^"speedtest alto = tudo perfeito^". Pode ter jitter/perda/bufferbloat.>>"%KB%"
echo - MITO: ^"abrir porta resolve jogo sob CGNAT^". NAO tem IP publico, nao abre.>>"%KB%"
echo - MITO: ^"cabo sempre bate o plano^". Cat5 velho/placa 100 trava em 100.>>"%KB%"
echo.>>"%KB%"
echo #####################################################>>"%KB%"
echo # PARTE 25 - CASOS DE CAMPO AVANCADOS>>"%KB%"
echo #####################################################>>"%KB%"
echo.>>"%KB%"
echo === CASO 8: ^"Sinal -18 dBm ^(otimo^) mas da erro/CRC^" ===>>"%KB%"
echo Sinal FORTE demais tambem satura. Se estiver acima de -8 ^(ex -5^),>>"%KB%"
echo por atenuador optico. Se -18 e mesmo assim erra, suspeitar de patch>>"%KB%"
echo cord ruim, ONU defeituosa, ou reflexao ^(APC/UPC misturado^).>>"%KB%"
echo.>>"%KB%"
echo === CASO 9: ^"Varios clientes do mesmo poste caem juntos^" ===>>"%KB%"
echo Nao e caso individual. Provavel: rogue ONU no PON, problema na CTO,>>"%KB%"
echo splitter, ou drop troncal. Acionar externa/NOC. Nao adianta trocar>>"%KB%"
echo equipamento de UM cliente.>>"%KB%"
echo.>>"%KB%"
echo === CASO 10: ^"Site abre no 4G mas nao no Wi-Fi de casa^" ===>>"%KB%"
echo Testar: ping por IP funciona? Se sim e site nao abre = DNS do roteador.>>"%KB%"
echo Trocar DNS pra 8.8.8.8/1.1.1.1 no roteador. flushdns nos aparelhos.>>"%KB%"
echo.>>"%KB%"
echo === CASO 11: ^"Camera nova nao acessa de fora^" ===>>"%KB%"
echo 1. Confirmar IP publico ^(CGNAT mata isso^). 100.64.x = CGNAT -^> pedir IP.>>"%KB%"
echo 2. Tem IP publico: reservar IP da camera, abrir porta, testar de fora.>>"%KB%"
echo 3. Duplo NAT: por em bridge/AP.>>"%KB%"
echo 4. DDNS pra nome fixo se IP muda.>>"%KB%"
echo.>>"%KB%"
echo === CASO 12: ^"PC gigabit mas so 94 Mbps^" ===>>"%KB%"
echo 94 Mbps e teto de porta 100 ^(fast ethernet^). Placa/porta/cabo em 100.>>"%KB%"
echo Ver ^"Velocidade^" do adaptador. Trocar cabo Cat5e/Cat6, testar outra>>"%KB%"
echo porta, checar se a placa e gigabit.>>"%KB%"
echo.>>"%KB%"
echo === CASO 13: ^"Telefone VoIP picotando, internet boa^" ===>>"%KB%"
echo Priorizar voz ^(QoS^) e checar jitter/perda. Se o Wi-Fi/link tem jitter,>>"%KB%"
echo a voz sofre mesmo com velocidade alta. Nao e defeito do telefone.>>"%KB%"
echo.>>"%KB%"
echo === CASO 14: ^"IPTV da operadora trava, streaming normal funciona^" ===>>"%KB%"
echo Multicast/IGMP. Ver IGMP snooping e se a TV precisa de porta/cabo>>"%KB%"
echo dedicado. Bridge errado quebra IPTV. Nao mexer no plano de internet.>>"%KB%"
echo.>>"%KB%"
echo === CASO 15: ^"Config do Wi-Fi volta sozinha depois que mudo^" ===>>"%KB%"
echo ACS/TR-069 reprovisionou. Mudar pelo painel da operadora, nao na ONU.>>"%KB%"
echo Ou pedir bridge e usar roteador proprio.>>"%KB%"
echo.>>"%KB%"
echo === CASO 16: ^"Fica bom quando reinicia, piora com horas^" ===>>"%KB%"
echo ONU/roteador esquentando ou vazamento de memoria. Melhorar ventilacao,>>"%KB%"
echo tirar do sol/lugar fechado, atualizar firmware. Se persistir, trocar equipamento.>>"%KB%"
echo.>>"%KB%"
echo === CASO 17: ^"Metade dos sites carrega, outra metade nao^" ===>>"%KB%"
echo Cheirar a MTU. Testar ping -f -l 1472 8.8.8.8. Se fragmenta, ajustar>>"%KB%"
echo MTU ^(ex 1492 em PPPoE^) no roteador.>>"%KB%"
echo.>>"%KB%"
echo === CASO 18: ^"Velocidade oscila muito, sinal optico varia^" ===>>"%KB%"
echo Sinal optico instavel ^(conector oxidando/frouxo, drop molhado, curva>>"%KB%"
echo intermitente^). Limpar/reencaixar; se varia sozinho, externa ^(drop/CTO^).>>"%KB%"
echo.>>"%KB%"
echo --- FIM DA BASE v2 --->>"%KB%"
echo Manter este material DENSO e organizado. Nao inflar com repeticao:>>"%KB%"
echo para o assistente, texto util ^> texto grande. Se precisar crescer,>>"%KB%"
echo adicionar CASOS reais e procedimentos, nao enchimento.>>"%KB%"
goto :eof

:: =========================================================
:: VERIFICAR_CHAVES - checagem de saude a cada execucao
::   - Telegram: testa DE VERDADE (getMe + getChat) - gratis
::   - IA: testa o FORMATO (sk-...) - nao gasta token
::   - Se achar problema, oferece colar a chave na hora
:: =========================================================
:VERIFICAR_CHAVES
if not defined IGN_REC set "IGN_REC=0"
set "PROB_TG="
set "PROB_IA="

:: --- checa FORMATO basico (anti-corrupcao) ---
:: Telegram so testa se o envio esta ligado
:: token deve ter ':' no meio - formato 123:AAA
:: chat deve comecar com - para grupo, ou ser numero
if /i "%TG_ENVIAR%"=="sim" (
  echo %TG_TOKEN% | find ":" >nul || set "PROB_TG=formato do token invalido"
  if "%TG_TOKEN%"=="x" set "PROB_TG=token nao configurado"
  if "%TG_CHAT%"=="x" set "PROB_TG=chat id nao configurado"
  if not defined TG_CHAT set "PROB_TG=chat id vazio"
)
:: IA so checa formato (nao gasta token)
if not "!IA_KEY!"=="x" (
  if not defined IA_KEY (
    set "PROB_IA=chave nao configurada"
  ) else (
    echo !IA_KEY! | find "sk-" >nul || set "PROB_IA=formato da chave invalido (deve comecar com sk-)"
  )
)

:: --- Telegram: teste REAL (gratis) se o formato passou ---
:: teste real do Telegram (fora de bloco, para o delayed expansion funcionar)
if /i not "%TG_ENVIAR%"=="sim" goto FIM_TESTE_TG
if defined PROB_TG goto FIM_TESTE_TG
set "PCHKTG=%TEMP%\lr_chk_tg.ps1"
del "%PCHKTG%" >nul 2>&1
echo param($token,$chat) >>"%PCHKTG%"
echo [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12 >>"%PCHKTG%"
echo try { >>"%PCHKTG%"
echo $me = Invoke-RestMethod -Uri ("https://api.telegram.org/bot"+$token+"/getMe") -TimeoutSec 8 >>"%PCHKTG%"
echo if (-not $me.ok) { Write-Output 'TOKEN_RUIM'; exit } >>"%PCHKTG%"
echo $ch = Invoke-RestMethod -Uri ("https://api.telegram.org/bot"+$token+"/getChat?chat_id="+$chat) -TimeoutSec 8 >>"%PCHKTG%"
echo if (-not $ch.ok) { Write-Output 'BOT_FORA_DO_GRUPO'; exit } >>"%PCHKTG%"
echo Write-Output 'OK' >>"%PCHKTG%"
echo } catch { Write-Output 'SEM_INTERNET' } >>"%PCHKTG%"
set "TGRES="
for /f "delims=" %%r in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PCHKTG%" "%TG_TOKEN%" "%TG_CHAT%"') do set "TGRES=%%r"
if "%TGRES%"=="TOKEN_RUIM" set "PROB_TG=token rejeitado pelo Telegram"
if "%TGRES%"=="BOT_FORA_DO_GRUPO" set "PROB_TG=o bot nao esta no grupo (chat id)"
:FIM_TESTE_TG

:: --- se tudo ok, sai calado ---
if not defined PROB_TG if not defined PROB_IA goto :eof

:: --- achou problema: mostra e oferece corrigir ---
:MOSTRAR_PROBLEMA
cls
color 0E
echo #############################################################
echo #          VERIFICACAO DE CONFIGURACAO                      #
echo #############################################################
echo.
echo   Encontrei um problema na configuracao salva:
echo.
if defined PROB_TG echo     [TELEGRAM] %PROB_TG%
if defined PROB_IA echo     [IA]       %PROB_IA%
echo.
echo   Voce pode corrigir agora (colar a chave certa) ou
echo   seguir assim mesmo.
echo.
echo     [T] Corrigir o Telegram
echo     [I] Corrigir a chave da IA
echo     [S] Seguir assim mesmo
echo.
choice /c TIS /n /m "  Escolha T, I ou S: "
set "OPC=%ERRORLEVEL%"
color 0A
if "%OPC%"=="3" goto IGNORAR_AVISO
if "%OPC%"=="1" goto CORRIGIR_TG
if "%OPC%"=="2" goto CORRIGIR_IA
goto :eof

:CORRIGIR_TG
cls
echo   --- Corrigir Telegram ---
echo.
echo   TOKEN do bot (BotFather). Ex: 123456:AAF...
set /p "TG_TOKEN=  Token: "
if defined TG_TOKEN set "TG_TOKEN=%TG_TOKEN:"=%"
echo.
echo   CHAT ID do grupo (comeca com -100...).
set /p "TG_CHAT=  Chat ID: "
if defined TG_CHAT set "TG_CHAT=%TG_CHAT:"=%"
set "TG_ENVIAR=sim"
call :SALVAR_CFG
echo.
echo   Telegram atualizado. Revalidando...
timeout /t 1 >nul
goto VERIFICAR_CHAVES

:CORRIGIR_IA
cls
echo   --- Corrigir chave da IA ---
echo.
echo   Cole a chave da DeepSeek (comeca com sk-).
set /p "IA_KEY=  Chave: "
if defined IA_KEY set "IA_KEY=!IA_KEY:"=!"
if defined IA_KEY set "IA_KEY=!IA_KEY:^=!"
if defined IA_KEY set "IA_KEY=!IA_KEY:&=!"
if defined IA_KEY set "IA_KEY=!IA_KEY:|=!"
if defined IA_KEY set "IA_KEY=!IA_KEY:<=!"
if defined IA_KEY set "IA_KEY=!IA_KEY:>=!"
if not defined IA_KEY set "IA_KEY=x"
call :SALVAR_CFG
echo.
echo   Chave da IA atualizada.
timeout /t 1 >nul
goto VERIFICAR_CHAVES

:: =========================================================
:: IGNORAR_AVISO - insiste 3x antes de deixar seguir com problema
:: =========================================================
:IGNORAR_AVISO
set /a "IGN_REC=%IGN_REC%+1"
if %IGN_REC% GEQ 4 goto :eof
cls
color 0C
echo #############################################################
echo #                  A T E N C A O                           #
echo #############################################################
echo.
echo   Voce escolheu SEGUIR sem corrigir (tentativa %IGN_REC% de 3).
echo.
echo   Ignorar isso tem consequencia:
if defined PROB_TG (
  echo     [TELEGRAM] os laudos NAO serao enviados ao grupo.
  echo                O responsavel nao vai receber o resultado.
)
if defined PROB_IA (
  echo     [IA] o assistente de IA NAO vai funcionar.
  echo          Voce perde a analise automatica do teste.
)
echo.
echo   Recomendamos corrigir agora (leva 10 segundos).
echo.
echo     [T] Corrigir o Telegram
echo     [I] Corrigir a chave da IA
echo     [S] Seguir assim mesmo (por sua conta)
echo.
choice /c TIS /n /m "  Escolha T, I ou S: "
set "OPC2=%ERRORLEVEL%"
color 0A
if "%OPC2%"=="1" goto CORRIGIR_TG
if "%OPC2%"=="2" goto CORRIGIR_IA
:: escolheu seguir de novo
if %IGN_REC% GEQ 3 goto IGNORAR_FINAL
goto IGNORAR_AVISO

:IGNORAR_FINAL
cls
color 0C
echo   -----------------------------------------------------------
echo   Ok, seguindo com a configuracao com problema.
echo   Lembre-se de corrigir depois no config.ini para ter
echo   o envio ao Telegram e o assistente de IA funcionando.
echo   -----------------------------------------------------------
color 0A
timeout /t 3 >nul
goto :eof

:: grava o config atual (reusado pelas correcoes)
:SALVAR_CFG
>"%CFG%" echo TG_ENVIAR=%TG_ENVIAR%
>>"%CFG%" echo TG_TOKEN=%TG_TOKEN%
>>"%CFG%" echo TG_CHAT=%TG_CHAT%
>>"%CFG%" echo IA_KEY=!IA_KEY!
goto :eof

:: =========================================================
:: SUB-ROTINA: CARREGAR / CRIAR / MIGRAR VELOCIDADE.INI (ABA 9)
::   Regra desta versao:
::     - 1a vez: o arquivo nao existe -> cria com os valores de
::       fabrica que estao no TOPO deste .bat.
::     - MESMA versao: le do arquivo. Entre uma atualizacao e
::       outra o tecnico pode editar o .ini a vontade que os
::       ajustes dele valem.
::     - versao DIFERENTE (o script se atualizou, ou o .ini e
::       antigo e nem tem a linha INI_VER): a ATUALIZACAO MANDA.
::       Todas as chaves da ABA 9 voltam para o valor do topo
::       deste .bat e o arquivo e regravado. Antes disso o .ini
::       antigo e copiado para velocidade.ini.bak.
::   Motivo: o servidor de teste (endereco, login e senha) e o
::   MESMO para todos os tecnicos, entao quem manda nele e o
::   .bat publicado, e nao a copia local de cada PC.
:: =========================================================
:CARREGAR_CONFIG_VEL
set "CFGVEL=%CFG_DIR%\velocidade.ini"
set "VEL_CHAVES=SRV_ATIVAR SRV_PRECONFIG SRV_PREFERENCIA SRV_URL_IPV4 SRV_URL_IPV6 SRV_LOGIN SRV_SENHA SRV_VELOCIDADE SRV_VELOCIDADE_UP SRV_DIRECAO SRV_MODO SRV_BLOCO SRV_CONEX_DL SRV_CONEX_UP"

:: guarda o valor DE FABRICA (topo do .bat) antes de ler o arquivo
for %%K in (%VEL_CHAVES%) do call :VEL_GUARDA %%K

if not exist "%CFGVEL%" goto CRIAR_CONFIG_VEL

set "INI_VER=0"
for /f "usebackq tokens=1,* delims==" %%a in ("%CFGVEL%") do call :VEL_SET "%%a" "%%b"

:: o arquivo foi gravado por esta MESMA versao: respeita o que esta la
if "%INI_VER%"=="%VER%" goto :eof

:: versao diferente: a atualizacao manda. Tudo volta para o de fabrica.
for %%K in (%VEL_CHAVES%) do call :VEL_RESTAURA %%K
copy /y "%CFGVEL%" "%CFGVEL%.bak" >nul 2>&1
set "VEL_ACAO=MIGRAR"
goto GRAVAR_CONFIG_VEL

:CRIAR_CONFIG_VEL
set "VEL_ACAO=CRIAR"
goto GRAVAR_CONFIG_VEL

:: ---- guarda o valor de fabrica em FAB_<chave> ----
:VEL_GUARDA
call set "FAB_%~1=%%%~1%%"
goto :eof

:: ---- devolve o valor de fabrica para a chave ----
:VEL_RESTAURA
call set "%~1=%%FAB_%~1%%"
goto :eof

:: ---- testa se da pra ESCREVER (regravar) num arquivo que JA existe ----
::   volta errorlevel 0 = pode gravar ; 1 = nao pode (travado/somente-leitura).
::   se o arquivo nem existe, considera "pode" (a pasta ja passou no teste 1).
::   como: tira o somente-leitura, copia o arquivo e regrava por cima com o
::   MESMO conteudo (nao muda nada) so pra ver se o Windows deixa. O erro do
::   copy vai pro >nul, entao nao suja a tela.
:LR_PODE_ESCREVER
if not exist "%~1" exit /b 0
attrib -r "%~1" >nul 2>&1
copy /y "%~1" "%~1.wtest" >nul 2>&1 || exit /b 1
copy /y "%~1.wtest" "%~1" >nul 2>&1
set "_LRW=%errorlevel%"
del "%~1.wtest" >nul 2>&1
exit /b %_LRW%

:: ---- aplica UMA linha do .ini, tirando espaco sobrando ----
::   entra: %1 = nome da chave   %2 = valor
::   chave desconhecida ou linha sem = : ignora em silencio
:VEL_SET
set "_K=%~1"
set "_V=%~2"
for /l %%i in (1,1,12) do if defined _K if "!_K:~-1!"==" " set "_K=!_K:~0,-1!"
for /l %%i in (1,1,12) do if defined _K if "!_K:~0,1!"==" " set "_K=!_K:~1!"
for /l %%i in (1,1,12) do if defined _V if "!_V:~-1!"==" " set "_V=!_V:~0,-1!"
for /l %%i in (1,1,12) do if defined _V if "!_V:~0,1!"==" " set "_V=!_V:~1!"
if not defined _K goto :eof
if /i "!_K!"=="INI_VER" set "INI_VER=!_V!"
if /i "!_K!"=="SRV_ATIVAR" set "SRV_ATIVAR=!_V!"
if /i "!_K!"=="SRV_PRECONFIG" set "SRV_PRECONFIG=!_V!"
if /i "!_K!"=="SRV_PREFERENCIA" set "SRV_PREFERENCIA=!_V!"
if /i "!_K!"=="SRV_URL_IPV4" set "SRV_URL_IPV4=!_V!"
if /i "!_K!"=="SRV_URL_IPV6" set "SRV_URL_IPV6=!_V!"
if /i "!_K!"=="SRV_LOGIN" set "SRV_LOGIN=!_V!"
if /i "!_K!"=="SRV_SENHA" set "SRV_SENHA=!_V!"
if /i "!_K!"=="SRV_VELOCIDADE" set "SRV_VELOCIDADE=!_V!"
if /i "!_K!"=="SRV_VELOCIDADE_UP" set "SRV_VELOCIDADE_UP=!_V!"
if /i "!_K!"=="SRV_DIRECAO" set "SRV_DIRECAO=!_V!"
if /i "!_K!"=="SRV_MODO" set "SRV_MODO=!_V!"
if /i "!_K!"=="SRV_BLOCO" set "SRV_BLOCO=!_V!"
if /i "!_K!"=="SRV_CONEX_DL" set "SRV_CONEX_DL=!_V!"
if /i "!_K!"=="SRV_CONEX_UP" set "SRV_CONEX_UP=!_V!"
goto :eof

:: ---- grava o velocidade.ini (criacao e migracao usam este mesmo) ----
:GRAVAR_CONFIG_VEL
:: garante que da pra gravar ANTES de sair escrevendo 44 linhas: evita a
:: chuva de "Acesso negado" e a falsa mensagem de "REGRAVADOS com sucesso".
attrib -r "%CFGVEL%" >nul 2>&1
call :LR_PODE_ESCREVER "%CFGVEL%"
if errorlevel 1 (
  :: travado onde esta -> cai pro perfil do usuario (sempre gravavel)
  set "CFGVEL=%APPDATA%\LaudoRede\velocidade.ini"
  if not exist "%APPDATA%\LaudoRede" mkdir "%APPDATA%\LaudoRede" >nul 2>&1
  attrib -r "!CFGVEL!" >nul 2>&1
)
>"%CFGVEL%" echo ; =====================================================
>>"%CFGVEL%" echo ; ABA 9 - TESTE DE VELOCIDADE NO SEU PROPRIO SERVIDOR
>>"%CFGVEL%" echo ; Edite com o Bloco de Notas e salve. Linha com ; na
>>"%CFGVEL%" echo ; frente e so comentario. Nao ponha aspas e nao deixe
>>"%CFGVEL%" echo ; espaco antes nem depois do sinal de igual.
>>"%CFGVEL%" echo ;
>>"%CFGVEL%" echo ; ATENCAO - quando o LAUDO DE REDE for ATUALIZADO,
>>"%CFGVEL%" echo ; este arquivo e REGRAVADO com os valores da versao
>>"%CFGVEL%" echo ; nova, e a versao anterior fica salva ao lado como
>>"%CFGVEL%" echo ; velocidade.ini.bak. Entre uma atualizacao e outra
>>"%CFGVEL%" echo ; o que voce editar aqui vale normalmente.
>>"%CFGVEL%" echo ;
>>"%CFGVEL%" echo ; INI_VER ..........: versao do script que gravou este
>>"%CFGVEL%" echo ;                     arquivo. NAO edite esta linha.
>>"%CFGVEL%" echo ; SRV_ATIVAR .......: sim / nao
>>"%CFGVEL%" echo ; SRV_PRECONFIG ....: sim = ja vem pronto (URL, login, senha)
>>"%CFGVEL%" echo ; SRV_PREFERENCIA ..: ipv4 / ipv6 / ambos
>>"%CFGVEL%" echo ; SRV_VELOCIDADE ...: Mbps do download, ou a palavra perguntar
>>"%CFGVEL%" echo ; SRV_VELOCIDADE_UP : Mbps do upload, ou a palavra perguntar
>>"%CFGVEL%" echo ; SRV_DIRECAO ......: download / upload / ambos / perguntar
>>"%CFGVEL%" echo ; SRV_MODO .........: so vale quando a direcao acaba em ambos
>>"%CFGVEL%" echo ;                     alternado = um de cada vez, 1 janela
>>"%CFGVEL%" echo ;                     juntos    = os dois juntos, 2 janelas
>>"%CFGVEL%" echo ;                     perguntar = o tecnico escolhe na hora
>>"%CFGVEL%" echo ; SRV_BLOCO ........: segundos de cada volta no alternado
>>"%CFGVEL%" echo ; SRV_CONEX_DL .....: conexoes ao mesmo tempo no download (1 a 8)
>>"%CFGVEL%" echo ; SRV_CONEX_UP .....: conexoes ao mesmo tempo no upload (1 a 8)
>>"%CFGVEL%" echo ;                     a velocidade pedida e DIVIDIDA entre elas
>>"%CFGVEL%" echo ;
>>"%CFGVEL%" echo INI_VER=%VER%
>>"%CFGVEL%" echo SRV_ATIVAR=%SRV_ATIVAR%
>>"%CFGVEL%" echo SRV_PRECONFIG=%SRV_PRECONFIG%
>>"%CFGVEL%" echo SRV_PREFERENCIA=%SRV_PREFERENCIA%
>>"%CFGVEL%" echo SRV_URL_IPV4=%SRV_URL_IPV4%
>>"%CFGVEL%" echo SRV_URL_IPV6=%SRV_URL_IPV6%
>>"%CFGVEL%" echo SRV_LOGIN=%SRV_LOGIN%
>>"%CFGVEL%" echo SRV_SENHA=%SRV_SENHA%
>>"%CFGVEL%" echo SRV_VELOCIDADE=%SRV_VELOCIDADE%
>>"%CFGVEL%" echo SRV_VELOCIDADE_UP=%SRV_VELOCIDADE_UP%
>>"%CFGVEL%" echo SRV_DIRECAO=%SRV_DIRECAO%
>>"%CFGVEL%" echo SRV_MODO=%SRV_MODO%
>>"%CFGVEL%" echo SRV_BLOCO=%SRV_BLOCO%
>>"%CFGVEL%" echo SRV_CONEX_DL=%SRV_CONEX_DL%
>>"%CFGVEL%" echo SRV_CONEX_UP=%SRV_CONEX_UP%
:: confere se REALMENTE gravou (procura a linha INI_VER que acabamos de por)
set "VEL_GRAVOU=0"
findstr /b /c:"INI_VER=%VER%" "%CFGVEL%" >nul 2>&1 && set "VEL_GRAVOU=1"
echo.
echo   -----------------------------------------------------
if "%VEL_GRAVOU%"=="0" goto VEL_AVISO_FALHOU
if /i "%VEL_ACAO%"=="SALVAR" goto VEL_AVISO_SALVOU
if /i "%VEL_ACAO%"=="MIGRAR" goto VEL_AVISO_MIGROU
echo   ABA 9: criei o arquivo de configuracao da velocidade:
echo   %CFGVEL%
echo.
echo   La voce muda a velocidade, as conexoes ao mesmo tempo
echo   e se download e upload rodam JUNTOS ou ALTERNADOS.
goto VEL_AVISO_FIM
:VEL_AVISO_SALVOU
echo   ABA 9: os dados que voce digitou foram SALVOS em:
echo   %CFGVEL%
echo.
echo   Na proxima visita a ABA 9 ja vem preenchida.
goto VEL_AVISO_FIM

:VEL_AVISO_MIGROU
echo   ABA 9: o script agora esta na v%VER%, entao os dados do
echo   servidor de teste foram REGRAVADOS com os valores desta
echo   versao:
echo   %CFGVEL%
echo.
echo   O arquivo anterior foi guardado como:
echo   velocidade.ini.bak
goto VEL_AVISO_FIM

:VEL_AVISO_FALHOU
echo   [ATENCAO] ABA 9: NAO consegui gravar o velocidade.ini.
echo   O arquivo pode estar travado por uma execucao anterior
echo   (as vezes aberta como administrador) ou marcado como
echo   somente-leitura. A ABA 9 segue com os valores de fabrica
echo   desta versao, mas sem salvar para a proxima visita.
echo.
echo   Para resolver de vez, faca UMA das opcoes:
echo     - rode o LAUDO DE REDE como ADMINISTRADOR uma vez, ou
echo     - apague o arquivo abaixo e rode de novo:
echo   %CFGVEL%
:VEL_AVISO_FIM
echo   -----------------------------------------------------
if /i "%VEL_ACAO%"=="SALVAR" (timeout /t 2 >nul) else (timeout /t 4 >nul)
goto :eof

:: =========================================================
:: SUB-ROTINA: ABA 9 - ARRUMA O NUMERO DE CONEXOES
::   entra:  %1 = NOME da variavel (ex: SRV_CONEX_DL)
::   sai:    a variavel vira um numero de 1 a 8 (lixo vira 4)
:: =========================================================
:SRV_LIMPA_CONEX
call set "_CX=%%%~1%%"
echo %_CX%| findstr /r "^[1-8]$" >nul || set "_CX=4"
set "%~1=%_CX%"
set "_CX="
goto :eof

:: =========================================================
:: SUB-ROTINA: ABA 9 - TESTA O LOGIN NO SERVIDOR PROPRIO
::   entra:  %1 = URL base    sai: SRV_OK / SRV_URL / SRV_MAXDL / SRV_MAXUL
:: =========================================================
:ABA9_LOGIN
set "U9=%~1"
if not defined U9 goto :eof
echo   Falando com %U9% ...
set "R9="
for /f "delims=" %%r in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PSRVLOG%" "%U9%" "%SRV_LOGIN%" "%SRV_SENHA%"') do set "R9=%%r"
if not defined R9 set "R9=FALHA|o PowerShell nao respondeu"
set "S9="
set "A9="
set "B9="
for /f "tokens=1-3 delims=|" %%a in ("%R9%") do (
  set "S9=%%a"
  set "A9=%%b"
  set "B9=%%c"
)
if /i not "%S9%"=="OK" goto ABA9_LOGIN_RUIM
set "SRV_URL=%U9%"
set "SRV_MAXDL=%A9%"
set "SRV_MAXUL=%B9%"
set "SRV_OK=1"
echo   [OK] Login aceito. Teto: download %A9% Mbps / upload %B9% Mbps
goto :eof
:ABA9_LOGIN_RUIM
set "SRV_MOTIVO=%A9%"
echo   [FALHA] %A9%
goto :eof

:: =========================================================
:: OBTER_MAC_ARP - procura o MAC do IP informado pelo tecnico
::   compara o 1o campo (IP) com o gateway e captura o 2o (MAC)
:: =========================================================
:OBTER_MAC_ARP
for /f "tokens=1,2" %%a in ('arp -a 2^>nul') do (
  if "%%a"=="%GW%" set "GW_MAC=%%b"
)
goto :eof

:CONFERIR_ALVO_PADRAO
if "%~1"=="4" (set "EXTRA_DIGITADO=!ALVO_INTERNET!") else (set "EXTRA_DIGITADO=!IPV6_USADO!")
:REPETIR_ALVO_PADRAO
echo   Conferindo a resposta do alvo de Internet IPv%~1...
call :VALIDAR_DESTINO_PING %~1
if defined EXTRA_ENDERECO (
  if "%~1"=="4" set "ALVO_INTERNET=!EXTRA_ENDERECO!"
  if "%~1"=="6" set "IPV6_USADO=!EXTRA_ENDERECO!"
  set "EXTRA_ENDERECO="
  goto :eof
)
color 0E
echo   [AVISO] Alvo IPv%~1 sem confirmacao. Motivo: !EXTRA_STATUS!
if "%~1"=="4" echo   Configurado: !ALVO_INTERNET!
if "%~1"=="6" echo   Configurado: !IPV6_USADO!
set "EXTRA_DIGITADO="
set /p "EXTRA_DIGITADO=  Novo alvo IPv%~1 (ENTER = manter o configurado sem confirmacao): "
color 0A
if defined EXTRA_DIGITADO goto REPETIR_ALVO_PADRAO
goto :eof

:VALIDAR_DESTINO_PING
set "EXTRA_ENDERECO="
call :PREPARAR_VALIDACAO_EXTRA
set "EXTRA_STATUS=ERRO"
for /f "tokens=1,2" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PEXTRA%" -Familia %~1 2^>nul') do (
  set "EXTRA_STATUS=%%i"
  if "%%i"=="OK" set "EXTRA_ENDERECO=%%j"
)
set "EXTRA_DIGITADO="
goto :eof

:LER_ALVO_EXTRA
set "EXTRA_DIGITADO="
set "EXTRA_ENDERECO="
set /p "EXTRA_DIGITADO=  Alvo EXTRA IPv%~1 (ENTER = nenhum): "
if not defined EXTRA_DIGITADO goto :eof
echo   Validando o endereco e a resposta do ping...
call :VALIDAR_DESTINO_PING %~1
if "%EXTRA_STATUS%"=="VAZIO" goto :eof
if defined EXTRA_ENDERECO (
  echo   [OK] %EXTRA_ENDERECO% respondeu ao ping IPv%~1.
  goto :eof
)
echo.
if "%EXTRA_STATUS%"=="INVALIDO" echo   [AVISO] Endereco invalido. Digite um IP ou um nome de host.
if "%EXTRA_STATUS%"=="FAMILIA" echo   [AVISO] O alvo nao tem um endereco IPv%~1.
if "%EXTRA_STATUS%"=="DNS" echo   [AVISO] Nao foi possivel resolver o nome do alvo.
if "%EXTRA_STATUS%"=="SEM_RESPOSTA" echo   [AVISO] O alvo nao respondeu ao ping IPv%~1.
if "%EXTRA_STATUS%"=="ERRO" echo   [AVISO] Nao foi possivel validar o alvo extra.
choice /c SN /n /m "  Digitar outro alvo? [S] sim  [N] seguir sem extra: "
if errorlevel 2 goto EXTRA_CANCELADO
if errorlevel 1 goto LER_ALVO_EXTRA
:EXTRA_CANCELADO
echo   Seguindo sem alvo extra IPv%~1.
goto :eof

:PREPARAR_VALIDACAO_EXTRA
if defined PEXTRA if exist "%PEXTRA%" goto :eof
set "PEXTRA=%TEMP%\lr_valida_extra_%STAMP%_%RANDOM%_%RANDOM%.ps1"
echo param([ValidateSet('4','6')][int]$Familia) >>"%PEXTRA%"
echo $ErrorActionPreference = 'Stop' >>"%PEXTRA%"
echo $target = ([string]$env:EXTRA_DIGITADO).Trim() >>"%PEXTRA%"
echo if (-not $target) { 'VAZIO'; exit } >>"%PEXTRA%"
echo $family = if ($Familia -eq 4) { [Net.Sockets.AddressFamily]::InterNetwork } else { [Net.Sockets.AddressFamily]::InterNetworkV6 } >>"%PEXTRA%"
echo $address = $null >>"%PEXTRA%"
echo if ($target.Contains(':')) { >>"%PEXTRA%"
echo     if ($target -notmatch '\A[0-9a-f:.]+(?:%%[0-9]+)?\z' -or -not [Net.IPAddress]::TryParse($target,[ref]$address)) { >>"%PEXTRA%"
echo         'INVALIDO'; exit >>"%PEXTRA%"
echo     } >>"%PEXTRA%"
echo } elseif ($target -match '\A[0-9.]+\z') { >>"%PEXTRA%"
echo     if ($target -notmatch '\A[0-9]{1,3}(\.[0-9]{1,3}){3}\z') { 'INVALIDO'; exit } >>"%PEXTRA%"
echo     $octets = [int[]]($target.Split('.')) >>"%PEXTRA%"
echo     if ($octets -gt 255) { 'INVALIDO'; exit } >>"%PEXTRA%"
echo     $address = [Net.IPAddress]::Parse($octets -join '.') >>"%PEXTRA%"
echo } else { >>"%PEXTRA%"
echo     if ([Net.IPAddress]::TryParse($target,[ref]$address)) { 'INVALIDO'; exit } >>"%PEXTRA%"
echo     try { >>"%PEXTRA%"
echo         $name = [Globalization.IdnMapping]::new().GetAscii($target) >>"%PEXTRA%"
echo     } catch { >>"%PEXTRA%"
echo         'INVALIDO'; exit >>"%PEXTRA%"
echo     } >>"%PEXTRA%"
echo     $label = '[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?' >>"%PEXTRA%"
echo     if ($name.TrimEnd([char]'.').Length -gt 253 -or $name -notmatch ('\A{0}(\.{0})*\.?\z' -f $label)) { >>"%PEXTRA%"
echo         'INVALIDO'; exit >>"%PEXTRA%"
echo     } >>"%PEXTRA%"
echo     try { >>"%PEXTRA%"
echo         $addresses = [Net.Dns]::GetHostAddresses($name) >>"%PEXTRA%"
echo     } catch { >>"%PEXTRA%"
echo         'DNS'; exit >>"%PEXTRA%"
echo     } >>"%PEXTRA%"
echo     if (-not $addresses) { 'DNS'; exit } >>"%PEXTRA%"
echo     $address = $addresses ^| Where-Object AddressFamily -eq $family ^| Select-Object -First 1 >>"%PEXTRA%"
echo } >>"%PEXTRA%"
echo if (-not $address -or $address.AddressFamily -ne $family -or $address.IsIPv4MappedToIPv6) { >>"%PEXTRA%"
echo     'FAMILIA'; exit >>"%PEXTRA%"
echo } >>"%PEXTRA%"
echo $ping = [Net.NetworkInformation.Ping]::new() >>"%PEXTRA%"
echo try { >>"%PEXTRA%"
echo     for ($attempt = 0; $attempt -lt 2; $attempt++) { >>"%PEXTRA%"
echo         $reply = $ping.Send($address,1500) >>"%PEXTRA%"
echo         if ($reply.Status -eq [Net.NetworkInformation.IPStatus]::Success) { >>"%PEXTRA%"
echo             'OK {0}' -f $address >>"%PEXTRA%"
echo             exit >>"%PEXTRA%"
echo         } >>"%PEXTRA%"
echo     } >>"%PEXTRA%"
echo     'SEM_RESPOSTA' >>"%PEXTRA%"
echo } catch { >>"%PEXTRA%"
echo     'ERRO' >>"%PEXTRA%"
echo } finally { >>"%PEXTRA%"
echo     $ping.Dispose() >>"%PEXTRA%"
echo } >>"%PEXTRA%"
goto :eof

:VALIDAR_IP_ROTEADOR
for /f "delims=" %%i in ('powershell -NoProfile -Command "$ip=([string]$env:IP_ROTEADOR_DIGITADO).Trim(); if($ip -match '\A[0-9]{1,3}(\.[0-9]{1,3}){3}\z'){ $partes=[int[]]($ip.Split('.')); if(-not ($partes -gt 255)){ $partes -join '.' } }" ^<nul 2^>nul') do set "GW=%%i"
goto :eof

:PREPARAR_VOZ
if defined PVOZ if exist "%PVOZ%" goto :eof
set "PVOZ=%TEMP%\lr_voz_%STAMP%_%RANDOM%_%RANDOM%.ps1"
echo param([string]$Texto,[string]$ArquivoWav,[switch]$Teste,[switch]$Worker) >>"%PVOZ%"
echo $ErrorActionPreference = 'Stop' >>"%PVOZ%"
echo if (-not $Worker) { >>"%PVOZ%"
echo     $p=$null >>"%PVOZ%"
echo     $ok=$false >>"%PVOZ%"
echo     $stage=$null >>"%PVOZ%"
echo     try { >>"%PVOZ%"
echo         $dir=if ($Teste) { $env:TEMP } else { Join-Path ([IO.Path]::GetDirectoryName($ArquivoWav)) '_controle' } >>"%PVOZ%"
echo         [void][IO.Directory]::CreateDirectory($dir) >>"%PVOZ%"
echo         $stage=Join-Path $dir ('voz_'+[guid]::NewGuid().ToString('N')+'.wav') >>"%PVOZ%"
echo         $cfg=New-Object Diagnostics.ProcessStartInfo >>"%PVOZ%"
echo         $cfg.FileName=Join-Path $PSHOME 'powershell.exe' >>"%PVOZ%"
echo         $cfg.UseShellExecute=$false >>"%PVOZ%"
echo         $cfg.CreateNoWindow=$true >>"%PVOZ%"
echo         $cfg.WindowStyle='Hidden' >>"%PVOZ%"
echo         $cfg.Arguments='-NoProfile -NonInteractive -ExecutionPolicy Bypass -File '+[char]34+$PSCommandPath+[char]34+' -Worker' >>"%PVOZ%"
echo         if ($Teste) { $cfg.Arguments+=' -Teste' } >>"%PVOZ%"
echo         $cfg.EnvironmentVariables['LR_AUDIO_TEXT']=$Texto >>"%PVOZ%"
echo         $cfg.EnvironmentVariables['LR_AUDIO_TMP']=$stage >>"%PVOZ%"
echo         $cfg.EnvironmentVariables['LR_AUDIO_OUT']=[string]$ArquivoWav >>"%PVOZ%"
echo         $p=[Diagnostics.Process]::Start($cfg) >>"%PVOZ%"
echo         $clock=[Diagnostics.Stopwatch]::StartNew() >>"%PVOZ%"
echo         $limit=if ($Teste) { 12000 } else { 8000 } >>"%PVOZ%"
echo         while ($clock.ElapsedMilliseconds -lt $limit) { >>"%PVOZ%"
echo             if (-not $Teste -and [IO.File]::Exists($ArquivoWav)) { $ok=$true; break } >>"%PVOZ%"
echo             if ($p.WaitForExit(80)) { >>"%PVOZ%"
echo                 $ok=if ($Teste) { $p.ExitCode -eq 0 } else { [IO.File]::Exists($ArquivoWav) } >>"%PVOZ%"
echo                 break >>"%PVOZ%"
echo             } >>"%PVOZ%"
echo         } >>"%PVOZ%"
echo         if (-not $ok -and -not $p.HasExited) { >>"%PVOZ%"
echo             $p.Kill() >>"%PVOZ%"
echo             [void]$p.WaitForExit(500) >>"%PVOZ%"
echo             Write-Warning 'Tempo esgotado ao preparar a voz. Continuando sem audio.' >>"%PVOZ%"
echo         } elseif (-not $ok) { >>"%PVOZ%"
echo             Write-Warning 'Voz indisponivel. Continuando sem audio.' >>"%PVOZ%"
echo         } elseif (-not $Teste) { >>"%PVOZ%"
echo             Write-Host ('Audio salvo: '+$ArquivoWav) >>"%PVOZ%"
echo             Write-Host 'Reproducao em segundo plano. Continuando o laudo...' >>"%PVOZ%"
echo         } >>"%PVOZ%"
echo     } catch { >>"%PVOZ%"
echo         Write-Warning ('Voz indisponivel. Continuando. '+$_.Exception.Message) >>"%PVOZ%"
echo     } finally { >>"%PVOZ%"
echo         if ($p) { $p.Dispose() } >>"%PVOZ%"
echo         if ($stage -and -not $ok) { Remove-Item -LiteralPath $stage -ErrorAction SilentlyContinue } >>"%PVOZ%"
echo     } >>"%PVOZ%"
echo     if ($Teste -and -not $ok) { exit 1 } >>"%PVOZ%"
echo     return >>"%PVOZ%"
echo } >>"%PVOZ%"
echo $Texto=$env:LR_AUDIO_TEXT >>"%PVOZ%"
echo $ArquivoWav=$env:LR_AUDIO_OUT >>"%PVOZ%"
echo $temporario=[bool]$Teste >>"%PVOZ%"
echo $wav = $env:LR_AUDIO_TMP >>"%PVOZ%"
echo function Save-WindowsVoice([string]$text,[string]$path) { >>"%PVOZ%"
echo     Add-Type -AssemblyName System.Runtime.WindowsRuntime >>"%PVOZ%"
echo     $synthType = [Windows.Media.SpeechSynthesis.SpeechSynthesizer,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime] >>"%PVOZ%"
echo     $streamType = [Windows.Media.SpeechSynthesis.SpeechSynthesisStream,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime] >>"%PVOZ%"
echo     $synth = $synthType::new() >>"%PVOZ%"
echo     try { >>"%PVOZ%"
echo         $pt = $synthType::AllVoices ^| Where-Object Language -eq 'pt-BR' ^| Select-Object -First 1 >>"%PVOZ%"
echo         if ($pt) { $synth.Voice = $pt } >>"%PVOZ%"
echo         $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() ^| Where-Object { >>"%PVOZ%"
echo             $_.Name -eq 'AsTask' -and $_.IsGenericMethodDefinition -and $_.GetParameters().Count -eq 1 -and >>"%PVOZ%"
echo                 $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation'+[char]96+'1' >>"%PVOZ%"
echo         } ^| Select-Object -First 1 >>"%PVOZ%"
echo         $operation = $synth.SynthesizeTextToStreamAsync($text) >>"%PVOZ%"
echo         $task = $asTask.MakeGenericMethod($streamType).Invoke($null,@($operation)) >>"%PVOZ%"
echo         if (-not $task.Wait(15000)) { $operation.Cancel(); throw 'Tempo esgotado ao sintetizar a voz.' } >>"%PVOZ%"
echo         $stream = $task.GetAwaiter().GetResult() >>"%PVOZ%"
echo         try { >>"%PVOZ%"
echo             $inputStream = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($stream.GetInputStreamAt(0)) >>"%PVOZ%"
echo             try { >>"%PVOZ%"
echo                 $file = [IO.File]::Create($path) >>"%PVOZ%"
echo                 try { $inputStream.CopyTo($file) } finally { $file.Dispose() } >>"%PVOZ%"
echo             } finally { $inputStream.Dispose() } >>"%PVOZ%"
echo         } finally { $stream.Dispose() } >>"%PVOZ%"
echo         return $synth.Voice.DisplayName >>"%PVOZ%"
echo     } finally { $synth.Dispose() } >>"%PVOZ%"
echo } >>"%PVOZ%"
echo function Save-ClassicVoice([string]$text,[string]$path) { >>"%PVOZ%"
echo     Add-Type -AssemblyName System.Speech >>"%PVOZ%"
echo     $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer >>"%PVOZ%"
echo     try { >>"%PVOZ%"
echo         $pt = $synth.GetInstalledVoices() ^| Where-Object { $_.Enabled -and $_.VoiceInfo.Culture.Name -eq 'pt-BR' } ^| Select-Object -First 1 >>"%PVOZ%"
echo         if ($pt) { $synth.SelectVoice($pt.VoiceInfo.Name) } >>"%PVOZ%"
echo         $synth.Volume = 100 >>"%PVOZ%"
echo         $synth.SetOutputToWaveFile($path) >>"%PVOZ%"
echo         $synth.Speak($text) >>"%PVOZ%"
echo         return $synth.Voice.Name >>"%PVOZ%"
echo     } finally { $synth.Dispose() } >>"%PVOZ%"
echo } >>"%PVOZ%"
echo $gerado = $false >>"%PVOZ%"
echo $reproduziu = $false >>"%PVOZ%"
echo try { >>"%PVOZ%"
echo     try { >>"%PVOZ%"
echo         $nome = Save-WindowsVoice $Texto $wav >>"%PVOZ%"
echo     } catch { >>"%PVOZ%"
echo         $erroWindows = $_.Exception.GetBaseException().Message >>"%PVOZ%"
echo         try { $nome = Save-ClassicVoice $Texto $wav } >>"%PVOZ%"
echo         catch { throw ('Voz do Windows: {0}. Voz classica: {1}' -f $erroWindows,$_.Exception.GetBaseException().Message) } >>"%PVOZ%"
echo     } >>"%PVOZ%"
echo     if ((Get-Item -LiteralPath $wav).Length -le 44) { throw 'WAV incompleto.' } >>"%PVOZ%"
echo     if (-not $temporario) { >>"%PVOZ%"
echo         [IO.File]::Move($wav,$ArquivoWav) >>"%PVOZ%"
echo         $wav=$ArquivoWav >>"%PVOZ%"
echo     } >>"%PVOZ%"
echo     $gerado = $true >>"%PVOZ%"
echo     if ($Teste) { Write-Host ('Voz: '+$nome) } >>"%PVOZ%"
echo     $maxPlaybackMs=if ($Teste) { 8000 } else { 180000 } >>"%PVOZ%"
echo     $player = New-Object System.Media.SoundPlayer -ArgumentList $wav >>"%PVOZ%"
echo     try { >>"%PVOZ%"
echo         $player.LoadTimeout=3000 >>"%PVOZ%"
echo         $playAction = [System.Delegate]::CreateDelegate([Action],$player,'PlaySync') >>"%PVOZ%"
echo         $playing = [System.Threading.Tasks.Task]::Run($playAction) >>"%PVOZ%"
echo         if (-not $playing.Wait($maxPlaybackMs)) { throw 'Tempo de reproducao esgotado.' } >>"%PVOZ%"
echo         $reproduziu = $true >>"%PVOZ%"
echo     } finally { $player.Dispose() } >>"%PVOZ%"
echo } catch { >>"%PVOZ%"
echo     if (-not $Teste) { >>"%PVOZ%"
echo         $status=Join-Path ([IO.Path]::GetDirectoryName($env:LR_AUDIO_TMP)) 'falha_voz.txt' >>"%PVOZ%"
echo         [IO.File]::WriteAllText($status,('Falha de voz: '+$_.Exception.GetBaseException().Message)) >>"%PVOZ%"
echo     } >>"%PVOZ%"
echo     $reproduziu=$false >>"%PVOZ%"
echo } finally { >>"%PVOZ%"
echo     if ($temporario -or -not $gerado) { Remove-Item -LiteralPath $wav -ErrorAction SilentlyContinue } >>"%PVOZ%"
echo } >>"%PVOZ%"
echo if (-not $reproduziu) { exit 1 } >>"%PVOZ%"
goto :eof

:ESCOLHER_CONEXAO_TESTE
set "CONEXAO_OPCAO="
set "CONEXAO="
set "CONEXAO_TIPO=WIFI"
set "CONEXAO_BANDA="
echo.
echo  ----------------------------------------------------
echo  CONEXAO USADA NO TESTE
echo  Mantenha apenas uma conexao ativa no computador.
echo    1 - Cabo de rede
echo    2 - Wi-Fi 2.4 GHz
echo    3 - Wi-Fi 5 GHz
echo    4 - Wi-Fi 6 GHz
echo    5 - Wi-Fi com banda nao informada
set /p "CONEXAO_OPCAO=  Informe a conexao [1 a 5]: "
if "!CONEXAO_OPCAO!"=="1" (
  set "CONEXAO_TIPO=CABO"
  set "CONEXAO=LAN por cabo"
)
if "!CONEXAO_OPCAO!"=="2" set "CONEXAO_BANDA=2.4 GHz"
if "!CONEXAO_OPCAO!"=="3" set "CONEXAO_BANDA=5 GHz"
if "!CONEXAO_OPCAO!"=="4" set "CONEXAO_BANDA=6 GHz"
if "!CONEXAO_OPCAO!"=="5" set "CONEXAO=Wi-Fi com banda nao informada"
if defined CONEXAO_BANDA set "CONEXAO=Wi-Fi %CONEXAO_BANDA%"
if not defined CONEXAO (
  echo   [AVISO] Escolha uma das opcoes de 1 a 5.
  goto ESCOLHER_CONEXAO_TESTE
)
echo   [OK] Conexao informada: %CONEXAO%
exit /b 0

:: Confirma a quantidade de conexoes antes de medir.
:VERIFICAR_CONEXAO_UNICA
set "CONEXAO_ESTADO=INCONCLUSIVO"
set "CONEXAO_ID="
for /f "tokens=1,2" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%PCONEXAO%" ^<nul 2^>nul') do (
  set "CONEXAO_ESTADO=%%i"
  set "CONEXAO_ID=%%j"
)
if defined CONEXAO_ID if "%CONEXAO_ESTADO%"=="CABO" goto CONEXAO_UNICA_DETECTADA
if defined CONEXAO_ID if "%CONEXAO_ESTADO%"=="WIFI" goto CONEXAO_UNICA_DETECTADA
if "%CONEXAO_ESTADO%"=="CABO_WIFI" goto CONEXOES_SIMULTANEAS
if "%CONEXAO_ESTADO%"=="VARIAS" goto CONEXOES_SIMULTANEAS
if /i not "%~1"=="INICIAR" exit /b 0
color 0E
echo.
echo   O Windows nao conseguiu conferir os adaptadores ativos.
echo   Confirme que deixou somente a conexao informada: %CONEXAO%
echo   No cabo, desconecte o Wi-Fi. No Wi-Fi, retire o cabo.
:CONFIRMAR_CONEXAO_UNICA_MANUAL
set "CONEXAO_OPCAO="
set /p "CONEXAO_OPCAO=  [S] So uma esta ativa   [R] Verificar de novo   [X] Sair: "
if /i "!CONEXAO_OPCAO!"=="R" goto VERIFICAR_CONEXAO_UNICA
if /i "!CONEXAO_OPCAO!"=="X" (color 0A & exit /b 1)
if /i not "!CONEXAO_OPCAO!"=="S" goto CONFIRMAR_CONEXAO_UNICA_MANUAL
color 0A
exit /b 0

:CONEXOES_SIMULTANEAS
color 0E
echo.
echo   =====================================================
echo   ATENCAO - TESTE BLOQUEADO
if "%CONEXAO_ESTADO%"=="CABO_WIFI" echo   Cabo e Wi-Fi estao conectados ao mesmo tempo.
if "%CONEXAO_ESTADO%"=="VARIAS" echo   Mais de uma conexao fisica esta ativa.
echo   Para continuar, deixe apenas uma conexao ativa.
echo   No cabo, desconecte o Wi-Fi. No Wi-Fi, retire o cabo.
goto OPCAO_RECHECAR_CONEXAO

:CONEXAO_UNICA_DETECTADA
if /i not "%~1"=="INICIAR" exit /b 0
if not defined CONEXAO_INICIAL_ID exit /b 0
if "%CONEXAO_ID%"=="%CONEXAO_INICIAL_ID%" exit /b 0
color 0E
echo.
echo   ATENCAO - A CONEXAO MUDOU DURANTE A CONFIGURACAO
echo   Reconecte somente a interface usada no inicio.
echo   Para testar a outra conexao, saia e abra o laudo novamente.

:OPCAO_RECHECAR_CONEXAO
echo.
choice /c RS /n /m "  [R] Verificar de novo   [S] Sair: "
set "CONEXAO_OPCAO=%ERRORLEVEL%"
color 0A
if "%CONEXAO_OPCAO%"=="1" goto VERIFICAR_CONEXAO_UNICA
exit /b 1

:ENCERRAR_CONEXAO
if defined PCONEXAO if exist "%PCONEXAO%" del /q "%PCONEXAO%" >nul 2>&1
exit /b 1

:COLETA_INCOMPLETA
set "REFAZER_DADOS_COLETA=S"
goto PERGUNTA_TECNICO

:LOCALIZAR
setlocal DisableDelayedExpansion
set "_ACHOU="
for /f "delims=" %%f in ('dir /b /a-d "%AQUI%%~2" 2^>nul') do if /i "%%~xf"==".exe" if not defined _ACHOU set "_ACHOU=%AQUI%%%f"
if not defined _ACHOU for /f "delims=" %%f in ('where "%~2" 2^>nul') do if /i "%%~xf"==".exe" if not defined _ACHOU set "_ACHOU=%%f"
if not defined _ACHOU for /f "delims=" %%f in ('dir /b /a-d "%USERPROFILE%\Downloads\%~2" 2^>nul') do if /i "%%~xf"==".exe" if not defined _ACHOU set "_ACHOU=%USERPROFILE%\Downloads\%%f"
if not defined _ACHOU for /f "delims=" %%f in ('dir /b /a-d "%USERPROFILE%\Desktop\%~2" 2^>nul') do if /i "%%~xf"==".exe" if not defined _ACHOU set "_ACHOU=%USERPROFILE%\Desktop\%%f"
if not defined _ACHOU call :LOCALIZAR_PACOTE "%~2"
endlocal & set "%~1=%_ACHOU%"
goto :eof

:: Busca limitada a pastas de teste reconheciveis, ate dois niveis.
:LOCALIZAR_PACOTE
set "_LAUDO_BUSCA=%~1"
set "_PS_BUSCA=%TEMP%\lr_busca_%RANDOM%_%RANDOM%.ps1"
echo $desktop = [Environment]::GetFolderPath('DesktopDirectory') >>"%_PS_BUSCA%"
echo $roots = @($env:AQUI, $desktop, (Join-Path $env:USERPROFILE 'Desktop'), (Join-Path $env:USERPROFILE 'Downloads')) >>"%_PS_BUSCA%"
echo function Find-Exe([string]$path) { >>"%_PS_BUSCA%"
echo     Get-ChildItem -LiteralPath $path -Filter $env:_LAUDO_BUSCA -File -ErrorAction SilentlyContinue ^| Where-Object Extension -eq '.exe' ^| Select-Object -First 1 >>"%_PS_BUSCA%"
echo } >>"%_PS_BUSCA%"
echo function Get-PackageFolders([string]$path) { >>"%_PS_BUSCA%"
echo     Get-ChildItem -LiteralPath $path -Directory -ErrorAction SilentlyContinue ^| Where-Object { >>"%_PS_BUSCA%"
echo         $_.Name -match '(?i)ookla^|speed^|velocidade^|fast^|laudo^|win(32^|64^|dows)^|x(86^|64)' -and >>"%_PS_BUSCA%"
echo             -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) >>"%_PS_BUSCA%"
echo     } >>"%_PS_BUSCA%"
echo } >>"%_PS_BUSCA%"
echo foreach ($root in ($roots ^| Where-Object { $_ } ^| Select-Object -Unique)) { >>"%_PS_BUSCA%"
echo     $exe = Find-Exe $root >>"%_PS_BUSCA%"
echo     if ($exe) { $exe.FullName; exit } >>"%_PS_BUSCA%"
echo     foreach ($folder in (Get-PackageFolders $root)) { >>"%_PS_BUSCA%"
echo         $exe = Find-Exe $folder.FullName >>"%_PS_BUSCA%"
echo         if ($exe) { $exe.FullName; exit } >>"%_PS_BUSCA%"
echo         foreach ($child in (Get-PackageFolders $folder.FullName)) { >>"%_PS_BUSCA%"
echo             $exe = Find-Exe $child.FullName >>"%_PS_BUSCA%"
echo             if ($exe) { $exe.FullName; exit } >>"%_PS_BUSCA%"
echo         } >>"%_PS_BUSCA%"
echo     } >>"%_PS_BUSCA%"
echo } >>"%_PS_BUSCA%"
for /f "delims=" %%f in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%_PS_BUSCA%" 2^>nul') do if not defined _ACHOU set "_ACHOU=%%f"
del /q "%_PS_BUSCA%" >nul 2>&1
goto :eof
