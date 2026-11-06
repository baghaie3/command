
$Drive = "F:"
$File = "$Drive\FILLER.BIN"
$BufferSize = 1MB
$Buffer = New-Object byte[] $BufferSize

$FreeSpace = [long](Get-PSDrive -Name "D").Free

$Reserve = 100MB
$TargetSize = $FreeSpace - $Reserve

if ($TargetSize -le 0) {
    throw "Insufficient free space."
}

$Stream = [System.IO.File]::Open(
    $File,
    [System.IO.FileMode]::Create,
    [System.IO.FileAccess]::Write,
    [System.IO.FileShare]::None
)

try {
    while ($TargetSize -gt 0) {
        $WriteSize = [int][Math]::Min(
            [long]$BufferSize,
            [long]$TargetSize
        )

        $Stream.Write($Buffer, 0, $WriteSize)
        $TargetSize -= $WriteSize
    }

    $Stream.Flush()
}
finally {
    $Stream.Dispose()
}

Write-Host "Completed successfully."
Write-Host "File: $File"
Write-Host "Size: $((Get-Item $File).Length / 1GB) GB"

