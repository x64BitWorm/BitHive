$env:CGO_ENABLED = 1
$env:GOOS = "windows"
$env:GOARCH = "amd64"
$env:CC = ""

go build -buildmode=c-shared -ldflags="-s -w" -o ../Frontend/hive/windows/libs/bithive.dll cmd/nativelib/main.go
