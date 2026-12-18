#!/usr/bin/env bash

#
# 2026/11/17
# xiechengqi
# Install Codex Cli
#

source /etc/profile
BASEURL="https://install.xiecq.top"
source <(curl -SsL $BASEURL/tool/common.sh)

main() {
# check location
countryCode=$(check_if_in_china)
[ ".${countryCode}" = "." ] && ERROR "Get country location fail ..."
INFO "Location: ${countryCode}"

# environment
serviceName="codex"
binary="codex"

versionUrl="https://api.github.com/repos/openai/codex/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL ${versionUrl} | jq -r .tag_name)
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="rust-v0.169.0"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/openai/codex/releases/download/${version}/codex-x86_64-unknown-linux-musl.tar.gz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"
downloadModeUrl="https://github.com/openai/codex/releases/download/${version}/codex-code-mode-host-x86_64-unknown-linux-musl.tar.gz"
[ "${countryCode}" = "China" ] && downloadModeUrl="${GITHUB_PROXY}/${downloadModeUrl}"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0
which codex-code-mode-host &> /dev/null && YELLOW "codex-code-mode-host has been installed, please remove $(which codex-code-mode-host) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/bin"

# link data dir
export CODEX_HOME="$HOME/.codex"
EXEC "mkdir -p ${CODEX_HOME}"
EXEC "ln -fs ${CODEX_HOME} ${installPath}/data"

# env
cat >> ${installPath}/env << EOF
export CODEX_BASE_URL=https://xxx/v1
export CODEX_API_KEY=
export CODEX_HOME=\$HOME/.codex
mkdir -p \${CODEX_HOME} && echo -e "model_provider = 'custom-api'\n[model_providers.custom-api]\nname = 'Custom API'\nbase_url = '\${CODEX_BASE_URL}'\nenv_key = 'CODEX_API_KEY'" > \${CODEX_HOME}/config.toml
alias codex="CODEX_HOME=\${{CODEX_HOME} CODEX_API_KEY=\${{CODEX_API_KEY} codex --search --sandbox=danger-full-access --ask-for-approval=never -c sandbox_workspace_write.network_access=true"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx -C ${installPath}/bin/ && mv -v ${installPath}/bin/codex-x86_64-unknown-linux-musl ${installPath}/bin/${binary} && chmod +x ${installPath}/bin/${binary}"
EXEC "curl -SsL ${downloadModeUrl} | tar zx -C ${installPath}/bin/ && mv -v ${installPath}/bin/codex-code-mode-host-x86_64-unknown-linux-musl ${installPath}/bin/codex-code-mode-host && chmod +x ${installPath}/bin/codex-code-mode-host"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "rm -f -v /usr/local/bin/codex-code-mode-host && ln -fs ${installPath}/bin/codex-code-mode-host /usr/local/bin/codex-code-mode-host"
EXEC "${binary} --version" && ${binary} --version

# disable daemin. (Since Codex CLI 0.157.0, the program has enabled the function of automatically starting the background daemon process (daemon_auto_start) by default.)
INFO "codex features disable daemon_auto_start" && codex features disable daemon_auto_start

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/Codex/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
