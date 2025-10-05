# split.ps1 - splits input.txt (in same foder) into 10,000-line chunks using streaming logic
$chunkSize = 10000
$inputFile = Join-Path $PSScriptRoot 'input.txt'

if (-not (Test-Path $inputFile)) {
    Write-Host "Missing input.txt next to this script."
    exit 1
}

$dir = Split-Path -Parent $inputFile
$base = [IO.Path]::GetFileNameWithoutExtension($inputFile)
$ext = [IO.Path]::GetExtension($inputFile)

$reader = [IO.StreamReader]::new($inputFile)
$writer = $null
$chunkIndex = 1
$linesInChunk = 0

try {
    while (($line = $reader.ReadLine()) -ne $null) {
        if ($linesInChunk -eq 0) {
            if ($writer) { $writer.Dispose() }
            $outfile = Join-Path $dir ("{0}_{1:D2}{2}" -f $base, $chunkIndex, $ext)
            $writer = [IO.StreamWriter]::new($outfile, $false)
            $chunkIndex++
        }
        $writer.WriteLine('prefix_' + $line + '_suffix')
        $linesInChunk++
        if ($linesInChunk -ge $chunkSize) {
            $linesInChunk = 0
        }
    }
}
finally {
    if ($writer) { $writer.Dispose() }
    $reader.Dispose()
}
Write-Host "Done."
