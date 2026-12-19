# Linux dev box for assembly, ELF, linker and runtime work.
# Builds natively for the host architecture: arm64 on Apple silicon, amd64 elsewhere.
#
# Build:  docker build -t asm-dev .
# Run:    docker run --rm -it --cap-add=SYS_PTRACE --security-opt seccomp=unconfined \
#           -v "$PWD":/src -w /src asm-dev
#         (SYS_PTRACE + seccomp=unconfined let gdb, strace and ltrace work)

ARG UBUNTU_VERSION=26.04
FROM ubuntu:${UBUNTU_VERSION}

ARG TARGETARCH
ARG USERNAME=dev
ARG NERD_FONT=JetBrainsMono

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    TZ=UTC

# Ubuntu's Docker image strips man pages; restore them so `man 2 write`, `man elf` work.
RUN apt-get update && apt-get install -y --no-install-recommends unminimize \
 && yes | unminimize \
 && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    # base + shell
    ca-certificates curl wget git sudo locales tzdata zsh tmux less \
    ripgrep fd-find fzf tree jq unzip xz-utils fontconfig file \
    man-db manpages manpages-dev manpages-posix-dev \
    # build tools
    build-essential gcc g++ make cmake ninja-build pkg-config autoconf automake libtool \
    python3 python3-pip python3-venv \
    # clang / LLVM (llvm-objdump, llvm-readelf, llvm-mca, llvm-nm, ...)
    clang clang-tools clang-format clangd lld lldb llvm \
    # assemblers
    nasm yasm \
    # ELF / binary inspection
    binutils elfutils patchelf pax-utils dwarfdump xxd bsdextrautils hexyl chrpath \
    # linker / runtime / libc variants
    libc6-dev libc6-dbg musl-tools \
    # debugging and tracing
    gdb gdb-multiarch strace ltrace valgrind \
    # run other-architecture ELF binaries (e.g. x86-64 on an arm64 host)
    qemu-user qemu-user-binfmt \
 && locale-gen en_US.UTF-8 \
 && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
 && rm -rf /var/lib/apt/lists/*

# Cross toolchain for the *other* architecture, to compare x86-64 and AArch64 output.
RUN apt-get update \
 && if [ "$TARGETARCH" = "arm64" ]; then \
        apt-get install -y --no-install-recommends gcc-x86-64-linux-gnu g++-x86-64-linux-gnu binutils-x86-64-linux-gnu libc6-dev-amd64-cross \
        # let dynamically linked x86-64 binaries run directly (Rosetta / qemu binfmt look in the native paths)
        && mkdir -p /lib64 \
        && ln -sf /usr/x86_64-linux-gnu/lib/ld-linux-x86-64.so.2 /lib64/ld-linux-x86-64.so.2 \
        && mkdir -p /usr/lib/x86_64-linux-gnu \
        && for f in /usr/x86_64-linux-gnu/lib/*.so*; do \
               [ -e "/usr/lib/x86_64-linux-gnu/${f##*/}" ] || ln -s "$f" /usr/lib/x86_64-linux-gnu/; \
           done; \
    else \
        apt-get install -y --no-install-recommends gcc-aarch64-linux-gnu g++-aarch64-linux-gnu binutils-aarch64-linux-gnu libc6-dev-arm64-cross; \
    fi \
 && rm -rf /var/lib/apt/lists/*

# Neovim: latest release (Ubuntu's package lags behind).
RUN case "$TARGETARCH" in \
        arm64) NVIM_ARCH=arm64 ;; \
        amd64) NVIM_ARCH=x86_64 ;; \
        *) echo "unsupported arch $TARGETARCH" && exit 1 ;; \
    esac \
 && curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz" \
    | tar -xz -C /opt \
 && ln -s "/opt/nvim-linux-${NVIM_ARCH}/bin/nvim" /usr/local/bin/nvim

# Non-root user with passwordless sudo. Ubuntu images ship a uid-1000 "ubuntu" user; replace it.
RUN (userdel -r ubuntu 2>/dev/null || true) \
 && useradd -m -u 1000 -s /usr/bin/zsh "$USERNAME" \
 && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$USERNAME" \
 && chmod 0440 "/etc/sudoers.d/$USERNAME"

USER $USERNAME
WORKDIR /home/$USERNAME

# oh-my-zsh (cloned rather than running the install script) + two common plugins.
RUN git clone --depth=1 https://github.com/smlobo/ohmyzsh.git ~/.oh-my-zsh \
 && git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions \
 && git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting \
 && git clone --depth=1 https://github.com/zdharma-continuum/history-search-multi-word ~/.oh-my-zsh/custom/plugins/history-search-multi-word \
 && cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc \
 && sed -i 's/^plugins=(git)/plugins=(git fzf zsh-autosuggestions history-search-multi-word zsh-syntax-highlighting)/' ~/.zshrc \
 && printf '\nexport EDITOR=nvim\nalias vim=nvim\n' >> ~/.zshrc

WORKDIR /src
CMD ["zsh"]
