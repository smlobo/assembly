# assembly
Assembly code

## Create a binary
```
clang <name>.s
gcc <name>.s
```

## Run in docker
```
docker run --rm -it -v "$PWD":/src -w /src gcc:latest bash
```
