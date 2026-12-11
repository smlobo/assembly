# assembly
Assembly code

## Create a binary
```
clang <name>.s [<name>-helper.c]
gcc <name>.s [<name>-helper.c]
```

## Run the binary
```
./a.out
```

## Run in docker
```
docker run --rm -it -v "$PWD":/src -w /src gcc:latest bash
```

## References

- https://github.com/smlobo/llvm

