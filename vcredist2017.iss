; scripts\products\vcredist2017.iss
; Visual C++ 2017 Redistributable product include (completo)
[CustomMessages]
vcredist2017_title=Visual C++ 2017 Redistributable
vcredist2017_title_x64=Visual C++ 2017 64-Bit Redistributable
vcredist2017_title_x86=Visual C++ 2017 32-Bit Redistributable

vcredist2017_size=13.7 MB
vcredist2017_size_x64=14.5 MB
vcredist2017_size_x86=13.7 MB

[Code]
const
  vcredist2017_url = 'http://download.microsoft.com/download/1/f/e/1febbdb2-aded-4e14-9063-39fb17e88444/vc_redist.x86.exe';
  vcredist2017_url_x64 = 'http://download.microsoft.com/download/3/b/f/3bf6e759-c555-4595-8973-86b7b4312927/vc_redist.x64.exe';

  vcredist2017_upgradecode_x86 = '{65E5BD06-6392-3027-8C26-853107D3CF1A}';
  vcredist2017_upgradecode_x64 = '{36F68A90-239C-34DF-B58C-64B30153CE35}';

procedure RegisterVCRedistIfNeeded(const FileName, MsgSuffix, Url, UpgradeCode: string; MinVersion: string);
begin
  // Si ya hay la version requerida instalada para esa arquitectura, no registramos
  if msiproductupgrade(UpgradeCode, MinVersion) then
    exit;

  // Registrar el producto (si Url == '' usara el archivo local que Inno extrae a {tmp})
  AddProduct(FileName,
    '/passive /norestart',
    CustomMessage('vcredist2017_title' + MsgSuffix),
    CustomMessage('vcredist2017_size' + MsgSuffix),
    Url,
    false,
    false,
    false);
end;

procedure vcredist2017(minVersion: string);
var
  filePath64Exe, filePath86Exe: string;
  found64, found86: Boolean;
  url64, url86: string;
begin
  // No instalar en IA64
  if IsIA64() then Exit;

  // Rutas en {tmp} - Inno las extrae ahi cuando construis el instalador en modo Offline
  filePath64Exe := ExpandConstant('{tmp}\vcredist2017_x64.exe');
  filePath86Exe := ExpandConstant('{tmp}\vcredist2017_x86.exe');

  found64 := FileExists(filePath64Exe);
  found86 := FileExists(filePath86Exe);

  url64 := vcredist2017_url_x64;
  url86 := vcredist2017_url;

  // Si estamos en modo offline y los archivos fueron empaquetados, Inno los deja en {tmp}.
  // Queremos registrar ambos si existen; si no existen y estamos en offline, avisamos.
  if found64 or found86 then
  begin
    if found64 then
      RegisterVCRedistIfNeeded('vcredist2017_x64.exe', '_x64', '', vcredist2017_upgradecode_x64, minVersion);
    if found86 then
      RegisterVCRedistIfNeeded('vcredist2017_x86.exe', '_x86', '', vcredist2017_upgradecode_x86, minVersion);

    // Salimos: ya registramos lo que habia localmente
    Exit;
  end;

  // No hay binarios locales en {tmp}. Si estamos en modo offline, fallamos con mensaje claro.
  #ifdef OFFLINE_MODE
    MsgBox('El instalador offline no encontró ninguno de:' + #13#10 +
           '  ' + filePath64Exe + #13#10 +
           '  ' + filePath86Exe + #13#10#13#10 +
           'Verificá que los ejecutables estén en src\dependencies y que ExtractTemporaryFiles los coloque en {tmp}.', mbError, MB_OK);
    Exit;
  #else
    // Modo online: añadimos según arquitectura del equipo (pero podemos agregar ambos si querés)
    // Aquí elegimos agregar la que corresponda al SO; si querés siempre las dos en online, podés duplicar las llamadas.
    if IsWin64() then
    begin
      RegisterVCRedistIfNeeded('vcredist2017_x64.exe', '_x64', url64, vcredist2017_upgradecode_x64, minVersion);
      // registramos x86 tambien en sistemas x64 porque a veces se necesita
      RegisterVCRedistIfNeeded('vcredist2017_x86.exe', '_x86', url86, vcredist2017_upgradecode_x86, minVersion);
    end
    else
    begin
      RegisterVCRedistIfNeeded('vcredist2017_x86.exe', '_x86', url86, vcredist2017_upgradecode_x86, minVersion);
    end;
  #endif
end;
