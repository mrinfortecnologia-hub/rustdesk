; MR SUPORTE (MR INFOR) - Instalador do acesso nao supervisionado.
; Parametros de compilacao: /DOrigem=<pasta do build "servico"> /DSaida=<pasta> /DVersao=<x.y.z>
;
; O que faz: copia o build "servico" para uma pasta temporaria, executa
; "--silent-install" (instalacao nativa do RustDesk: copia para Arquivos de
; Programas, cria o servico do Windows com inicio automatico e o inicia),
; gera uma senha permanente forte e exclusiva para ESTE computador e a define
; com "--password". A senha aparece uma unica vez, na ultima tela.
;
; Nao altera antivirus nem firewall alem da regra de entrada/saida que o
; proprio RustDesk cria para o seu executavel.

#ifndef Origem
  #error Informe /DOrigem=<pasta do build servico>
#endif
#ifndef Saida
  #define Saida "."
#endif
#ifndef Versao
  #define Versao "1.0.0"
#endif

[Setup]
AppName=MR SUPORTE - Acesso Permanente
AppVersion={#Versao}
AppPublisher=MR INFOR
CreateAppDir=no
Uninstallable=no
DisableProgramGroupPage=yes
PrivilegesRequired=admin
MinVersion=10.0
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#Saida}
OutputBaseFilename=MR SUPORTE Acesso Permanente
SetupIconFile=..\..\res\mr_icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
DisableWelcomePage=no

[Languages]
Name: "pt"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
WelcomeLabel2=Este instalador habilita o acesso remoto PERMANENTE a este computador pela equipe da MR INFOR, mesmo sem ninguem na frente da maquina.%n%nUse somente em computadores previamente autorizados pelo proprietario.

[Files]
Source: "{#Origem}\*"; DestDir: "{tmp}\mrs"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "scripts\Trocar-Senha.ps1"; DestDir: "{tmp}\mrs_scripts"; Flags: ignoreversion
Source: "scripts\Revogar-Acesso.ps1"; DestDir: "{tmp}\mrs_scripts"; Flags: ignoreversion
Source: "scripts\_comum.ps1"; DestDir: "{tmp}\mrs_scripts"; Flags: ignoreversion

[Code]
const
  NomeApp = 'MR-SUPORTE-ACESSO';

var
  PagAuth: TWizardPage;
  ChkAuth: TNewCheckBox;
  PagSenha: TWizardPage;
  LblSenha: TNewStaticText;
  EdtId: TEdit;
  EdtSenha: TEdit;
  Instalou: Boolean;

function InitializeSetup: Boolean;
begin
  Result := True;
  if WizardSilent then
  begin
    { A senha so e exibida na tela final; em modo silencioso ela ficaria perdida. }
    MsgBox('Este instalador nao pode ser executado em modo silencioso: a senha gerada precisa ser exibida e anotada.', mbError, MB_OK);
    Result := False;
  end;
end;

function ExeInstalado: String;
begin
  Result := ExpandConstant('{commonpf}\' + NomeApp + '\' + NomeApp + '.exe');
end;

{ Executa o programa e devolve o que ele escreveu na saida. O RustDesk e um
  aplicativo grafico: o "| more" faz o cmd esperar o termino. }
function ExecutarComSaida(const Exe, Args: String; var Saida: String): Boolean;
var
  Rc: Integer;
  Arq: String;
  S: AnsiString;
begin
  Arq := ExpandConstant('{tmp}\mrs_out.txt');
  DeleteFile(Arq);
  Result := Exec(ExpandConstant('{cmd}'),
    '/s /c ""' + Exe + '" ' + Args + ' 2>&1 | more > "' + Arq + '""',
    '', SW_HIDE, ewWaitUntilTerminated, Rc);
  Saida := '';
  if LoadStringFromFile(Arq, S) then
    Saida := String(S);
  DeleteFile(Arq);
end;

{ Senha de 20 caracteres, sorteio sem vies com o gerador criptografico do Windows. }
function GerarSenha: String;
var
  Rc: Integer;
  Arq: String;
  S: AnsiString;
begin
  Result := '';
  Arq := ExpandConstant('{tmp}\mrs_pw.txt');
  DeleteFile(Arq);
  Exec('powershell.exe',
    '-NoProfile -ExecutionPolicy Bypass -Command "' +
    '$a=''ABCDEFGHJKMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'';' +
    '$n=$a.Length;$m=256-(256 % $n);$b=New-Object byte[] 1;' +
    '$r=[Security.Cryptography.RandomNumberGenerator]::Create();$s='''';' +
    'while($s.Length -lt 20){$r.GetBytes($b);if($b[0] -lt $m){$s+=$a[$b[0] % $n]}};' +
    '[IO.File]::WriteAllText(''' + Arq + ''',$s)"',
    '', SW_HIDE, ewWaitUntilTerminated, Rc);
  if LoadStringFromFile(Arq, S) then
    Result := Trim(String(S));
  DeleteFile(Arq);
end;

procedure InitializeWizard;
var
  Rotulo: TNewStaticText;
begin
  { Pagina de autorizacao do proprietario }
  PagAuth := CreateCustomPage(wpWelcome, 'Autorizacao', 'Confirme antes de continuar');
  Rotulo := TNewStaticText.Create(PagAuth);
  Rotulo.Parent := PagAuth.Surface;
  Rotulo.Left := 0;
  Rotulo.Top := 0;
  Rotulo.Width := PagAuth.SurfaceWidth;
  Rotulo.AutoSize := False;
  Rotulo.WordWrap := True;
  Rotulo.Height := ScaleY(70);
  Rotulo.Caption := 'O acesso permanente permite que a equipe da MR INFOR conecte a este computador a qualquer momento, usando uma senha exclusiva gerada agora. ' +
    'A conexao continua visivel nesta maquina e o acesso pode ser revogado a qualquer hora.';
  ChkAuth := TNewCheckBox.Create(PagAuth);
  ChkAuth.Parent := PagAuth.Surface;
  ChkAuth.Left := 0;
  ChkAuth.Top := ScaleY(90);
  ChkAuth.Width := PagAuth.SurfaceWidth;
  ChkAuth.Height := ScaleY(34);
  ChkAuth.Caption := 'Declaro que o proprietario deste computador autorizou o acesso remoto permanente pela MR INFOR.';

  { Pagina com ID e senha, mostrada uma unica vez ao final }
  PagSenha := CreateCustomPage(wpInstalling, 'Acesso permanente configurado', 'Anote agora: esta senha nao sera mostrada novamente');
  LblSenha := TNewStaticText.Create(PagSenha);
  LblSenha.Parent := PagSenha.Surface;
  LblSenha.Left := 0;
  LblSenha.Top := 0;
  LblSenha.Width := PagSenha.SurfaceWidth;
  LblSenha.AutoSize := False;
  LblSenha.WordWrap := True;
  LblSenha.Height := ScaleY(60);
  LblSenha.Caption := 'Guarde o ID e a senha abaixo no gerenciador de senhas da MR INFOR (selecione o texto e use Ctrl+C). ' +
    'A senha e exclusiva deste computador e nao fica gravada em nenhum arquivo.';

  Rotulo := TNewStaticText.Create(PagSenha);
  Rotulo.Parent := PagSenha.Surface;
  Rotulo.Left := 0;
  Rotulo.Top := ScaleY(70);
  Rotulo.Caption := 'ID deste computador:';
  EdtId := TEdit.Create(PagSenha);
  EdtId.Parent := PagSenha.Surface;
  EdtId.Left := 0;
  EdtId.Top := ScaleY(88);
  EdtId.Width := PagSenha.SurfaceWidth;
  EdtId.ReadOnly := True;

  Rotulo := TNewStaticText.Create(PagSenha);
  Rotulo.Parent := PagSenha.Surface;
  Rotulo.Left := 0;
  Rotulo.Top := ScaleY(124);
  Rotulo.Caption := 'Senha permanente:';
  EdtSenha := TEdit.Create(PagSenha);
  EdtSenha.Parent := PagSenha.Surface;
  EdtSenha.Left := 0;
  EdtSenha.Top := ScaleY(142);
  EdtSenha.Width := PagSenha.SurfaceWidth;
  EdtSenha.ReadOnly := True;
  EdtSenha.Font.Name := 'Consolas';
  EdtSenha.Font.Size := 12;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = PagAuth.ID then
    if not ChkAuth.Checked then
    begin
      MsgBox('Marque a confirmacao de autorizacao para continuar.', mbInformation, MB_OK);
      Result := False;
    end;
end;

procedure ConfigurarAcesso;
var
  Senha, Saida, Dir: String;
  i: Integer;
  Ok: Boolean;
  Rc: Integer;
begin
  Instalou := False;
  Senha := GerarSenha;
  if Length(Senha) < 20 then
  begin
    EdtSenha.Text := 'FALHA ao gerar a senha';
    Exit;
  end;

  WizardForm.StatusLabel.Caption := 'Instalando o servico MR SUPORTE...';
  Exec(ExpandConstant('{tmp}\mrs\rustdesk.exe'), '--silent-install', ExpandConstant('{tmp}\mrs'), SW_HIDE, ewWaitUntilTerminated, Rc);

  { O servico demora alguns segundos para aceitar comandos: tenta por ate ~2 minutos. }
  WizardForm.StatusLabel.Caption := 'Definindo a senha exclusiva deste computador...';
  Ok := False;
  for i := 1 to 40 do
  begin
    if FileExists(ExeInstalado) then
    begin
      ExecutarComSaida(ExeInstalado, '--password "' + Senha + '"', Saida);
      if Pos('Done!', Saida) > 0 then
      begin
        Ok := True;
        Break;
      end;
    end;
    Sleep(3000);
  end;

  if not Ok then
  begin
    EdtSenha.Text := 'FALHA: a senha nao foi definida';
    EdtId.Text := '';
    Exit;
  end;

  { Copia os scripts de manutencao para a pasta do programa. }
  Dir := ExpandConstant('{commonpf}\' + NomeApp);
  FileCopy(ExpandConstant('{tmp}\mrs_scripts\Trocar-Senha.ps1'), Dir + '\Trocar-Senha.ps1', False);
  FileCopy(ExpandConstant('{tmp}\mrs_scripts\Revogar-Acesso.ps1'), Dir + '\Revogar-Acesso.ps1', False);
  FileCopy(ExpandConstant('{tmp}\mrs_scripts\_comum.ps1'), Dir + '\_comum.ps1', False);

  Saida := '';
  for i := 1 to 10 do
  begin
    ExecutarComSaida(ExeInstalado, '--get-id', Saida);
    Saida := Trim(Saida);
    if Saida <> '' then Break;
    Sleep(2000);
  end;
  if Saida = '' then Saida := '(abra o MR SUPORTE para ver o ID)';

  EdtId.Text := Saida;
  EdtSenha.Text := Senha;
  Instalou := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    ConfigurarAcesso;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if (CurPageID = wpFinished) and (not Instalou) then
    MsgBox('A configuracao do acesso permanente NAO foi concluida. Desinstale "MR-SUPORTE-ACESSO" em Aplicativos e execute este instalador novamente.', mbError, MB_OK);
end;
