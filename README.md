## Go Bash Completion

This script dynamically generates completion values based on the help output of the go command.

Copy contents of `go-bash-completion.sh` file to `~/.bash_completion`.  
open new terminal and try auto completion.


```sh
bash$ go version 
go version go1.27.5 linux/amd64

bash$ go [tab]
bug        doc        fmt        help       mod        test       vet        
build      env        generate   install    run        tool       work       
clean      fix        get        list       telemetry  version

bash$ go help [tab]
bug              doc              go.mod           module-auth      testfunc
build            env              goauth           modules          tool
buildconstraint  environment      gopath           packages         vcs
buildjson        filetype         goproxy          private          version
buildmode        fix              importpath       run              vet
c                fmt              install          telemetry        work
cache            generate         list             test             
clean            get              mod              testflag  

bash$ go build -[tab]
-C              -cover          -ldflags        -o              -toolexec
-a              -covermode      -linkshared     -overlay        -trimpath
-asan           -coverpkg       -mod            -p              -v
-asmflags       -gccgoflags     -modcacherw     -pgo            -work
-buildmode      -gcflags        -modfile        -pkgdir         -x
-buildvcs       -installsuffix  -msan           -race           
-compiler       -json           -n              -tags 

bash$ go build -buildmode=[tab]
archive    c-archive  c-shared   default    exe        pie        plugin     shared

bash$ go env [tab]
AR                     GO111MODULE            GOMOD
CC                     GO386                  GOMODCACHE
CGO_CFLAGS             GOAMD64                GONOPROXY
CGO_CFLAGS_ALLOW       GOARCH                 GONOSUMDB
CGO_CFLAGS_DISALLOW    GOARM                  GOOS
. . .
```
