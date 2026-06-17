
#
# STAGE Builder
#
FROM dhi.io/alpine-base:3.24-dev AS builder

# Pull packages from 'edge' repositories
#  required for nvim v0.12.0+ (as of 2026/06/11)
RUN \
  echo -e "https://dl-cdn.alpinelinux.org/alpine/edge/main\nhttps://dl-cdn.alpinelinux.org/alpine/edge/community\n" \
  | tee /etc/apk/repositories \
  > /dev/null

# Required dependencies to run Devcontainers
#  Note: the specific version of git is important for dependecy copy in the hardening stage
RUN \
  apk add --no-cache git=2.54.0-r0

# Required basic Neovim environment
RUN \
  apk add --no-cache neovim=0.12.2-r0 neovim-doc=0.12.2-r0

#
# STAGE Final
#
FROM builder AS final

# Setup nonroot user:

RUN \
  mkdir -p /home/nonroot/.config \
  # Link the workspace nvim config to the current machine
  && chown -R nonroot:nonroot /home/nonroot \
  && ln -s /workspaces/nvim-config/ /home/nonroot/.config/nvim

USER nonroot

WORKDIR /workspaces/nvim-config

# Expose Neovim headless as a service
EXPOSE 6666

ENTRYPOINT [ "nvim", "--headless", "--listen", "0.0.0.0:6666" ]

