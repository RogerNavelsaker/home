param()

$procs = Get-Process LemonadeServer,llama-server -ErrorAction SilentlyContinue
if (-not $procs) {
    "No LemonadeServer or llama-server processes are running."
    exit 0
}

$procs | ForEach-Object {
    "Stopping $($_.ProcessName) pid=$($_.Id)"
    Stop-Process -Id $_.Id -Force
}