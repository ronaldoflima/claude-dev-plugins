param([switch]$Probe)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows required.' }
@(Get-WinUserLanguageList) | ForEach-Object { $_ | Format-List LanguageTag, InputMethodTips }
if (-not $Probe) { return }
if ([Environment]::OSVersion.Version.Build -lt 14393) { throw 'Probe requires Windows 10 1607 or newer for state-preserving translation.' }
# Read already-loaded layouts; never activate, install or remove a layout.
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class NativeKeys {
 [DllImport("user32.dll")] public static extern int GetKeyboardLayoutList(int n, [Out] IntPtr[] layouts);
 [DllImport("user32.dll")] public static extern uint MapVirtualKeyEx(uint code, uint type, IntPtr layout);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int ToUnicodeEx(uint vk,uint scan,byte[] state,StringBuilder text,int count,uint flags,IntPtr layout);
 public static string Translate(uint scan, int modifiers, IntPtr layout) {
   var state=new byte[256];
   if ((modifiers&1)!=0) state[0x10]=0x80;
   if ((modifiers&2)!=0) { state[0x11]=0x80; state[0x12]=0x80; }
   var text=new StringBuilder(16);
   var vk=MapVirtualKeyEx(scan,3,layout);
   int count=ToUnicodeEx(vk,scan,state,text,16,4,layout);
   if (count==0) return "";
   return (count<0 ? "dead:" : "")+text.ToString(0, Math.Min(Math.Abs(count), text.Length));
 }
}
"@
$n = [NativeKeys]::GetKeyboardLayoutList(0, $null)
$layouts = New-Object IntPtr[] $n
[void][NativeKeys]::GetKeyboardLayoutList($n, $layouts)
$layoutId = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\00010416').'Layout Id'
$expected = ((0xf000L -bor [Convert]::ToInt64($layoutId,16)) -shl 16) -bor 0x0416L
$br = @($layouts | Where-Object { ($_.ToInt64() -band 0xffffffffL) -eq $expected })
# Match the variant Layout Id, not merely the Portuguese language identifier.
$layouts | ForEach-Object { 'Loaded HKL: {0:X8}' -f ($_.ToInt64() -band 0xffffffffL) }
if ($br.Count -ne 1) { throw 'Expected loaded ABNT2 HKL matching registry Layout Id. Confirm the layout before probing; nothing changed.' }
$targets = @('ç','Ç','dead:~','~','/','?','\','|','[',']','{','}','@','#','$','%','&','*','(',')','-','_','=','+')
foreach ($scan in 1..53) {
 foreach ($mod in 0..3) {
  $value = [NativeKeys]::Translate($scan,$mod,$br[0])
  if ($targets -ccontains $value) {
   [pscustomobject]@{Scan=('SC{0:X3}' -f $scan); Modifier=@('none','Shift','AltGr','Shift+AltGr')[$mod]; Text=$value}
  }
 }
}
$cases = @(
 @{Scan=0x27; Mod=0; Want='ç'}, @{Scan=0x27; Mod=1; Want='Ç'},
 @{Scan=0x28; Mod=0; Want='dead:~'},
 @{Scan=0x10; Mod=2; Want='/'}, @{Scan=0x11; Mod=2; Want='?'},
 @{Scan=0x56; Mod=0; Want='\'}, @{Scan=0x56; Mod=1; Want='|'}
)
foreach ($case in $cases) {
 $actual = [NativeKeys]::Translate($case.Scan,$case.Mod,$br[0])
 if ($actual -cne $case.Want) { throw ('Native translation mismatch at SC{0:X3}: expected {1}, got {2}' -f $case.Scan,$case.Want,$actual) }
}
'PASS: seven native translations, including ISO SC056 (absent on ANSI).'
'API translation only; no physical input, dead-key composition or application behavior verified.'
'No layout or language settings were changed. ToUnicodeEx flag 4 leaves keyboard state unchanged.'
