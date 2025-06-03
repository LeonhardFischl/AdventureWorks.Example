Param (
	[string]$RootPath=(Split-Path $MyInvocation.InvocationName -Parent),
	[string]$FileMask="*.SCHEMA.sql;*.TABLE.sql"
)

$RootPath = $RootPath.TrimEnd("\") + "\";
$Files = Get-ChildItem -Path $RootPath -Recurse -Include $FileMask.Split(";")
#exit

function Log($message)
{
	Write-Host $message -foregroundcolor "Green"
}

Log "==> $($MyInvocation.MyCommand.Name)"
Log "`tProcess [$RootPath]"

$CrLf1 = "`r`n"
$CrLf2 = $CrLf1 + $CrLf1
$CrLf3 = $CrLf1 + $CrLf1 + $CrLf1
$1xGO = $CrLf1 + $CrLf1 + "GO"
$2xGO = $1xGO + $1xGO
foreach ($File in $Files) {
	$OldContent = (Get-Content -Raw $File)
	# Normalize New-Lines
	$NewContent = $OldContent.Replace("`r", "").Replace("`n", $CrLf1)
	# Replace 3x new lines with 2x
	$NewContent = $NewContent.Replace($CrLf3, $CrLf2).Replace($CrLf3, $CrLf2).Replace($CrLf3, $CrLf2).Replace($CrLf3, $CrLf2).Replace($CrLf3, $CrLf2).Replace($CrLf3, $CrLf2);
	$NewContent = $NewContent.Replace($2xGO, $1xGO).Replace($2xGO, $1xGO);
	# Replace 2x new lines with 1x at the end of file
	$NewContent = $NewContent.TrimEnd("`r", "`n") + $CrLf1;
	if ($NewContent -ne $OldContent) {
		# Display file path
		"`t$("~" + $File.FullName.SubString($RootPath.Length-1)) => $($OldContent.Length):$($NewContent.Length)"
		# Write changed content back
		Set-Content $File $NewContent -NoNewline
	}
}

Log "<== $($MyInvocation.MyCommand.Name)"
