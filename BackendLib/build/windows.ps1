$env:CGO_ENABLED = 1
$env:GOOS = "windows"
$env:GOARCH = "amd64"
$env:CC = ""

go build -trimpath -buildvcs=false -buildmode=c-shared -ldflags="-s -w -buildid=" -o ../Frontend/hive/windows/libs/bithive.dll cmd/nativelib/main.go
