#!/usr/bin/env bash

#
# 2026/12/18
# xiechengqi
# Install Freehand Cli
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
serviceName="freehand"
binary="freehand"

[ "$(uname -s)" = "Linux" ] || ERROR "Only Linux is supported ..."
case "$(uname -m)" in
  x86_64|amd64) arch="x64" ;;
  aarch64|arm64) arch="arm64" ;;
  *) ERROR "Unsupported architecture: $(uname -m)" ;;
esac
INFO "Architecture: ${arch}"

versionUrl="https://api.github.com/repos/Xiechengqi/FreeHand/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL "${versionUrl}" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
if [ -z "${version}" ] || [ "${version}" = "null" ]; then
  version="v0.1.5"
fi
versionNumber="${version#v}"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/Xiechengqi/FreeHand/releases/download/${version}/freehand-${versionNumber}-linux-${arch}.tar.gz"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "mkdir -p ${installPath}"

# link data dir
export FREEHAND_HOME="$HOME/.freehand"
EXEC "mkdir -p ${FREEHAND_HOME}"
EXEC "chmod 700 ${FREEHAND_HOME}"
if [ -e "${installPath}/data" ] && [ ! -L "${installPath}/data" ]; then
  ERROR "${installPath}/data exists and is not a symlink, move it to ${FREEHAND_HOME} first ..."
fi
EXEC "ln -sfn ${FREEHAND_HOME} ${installPath}/data"

# install binaries
EXEC "rm -rf ${installPath}/bin ${installPath}/bin.bak ${installPath}/bin.new"
EXEC "mkdir -p ${installPath}/bin"

# env
cat > ${installPath}/env << EOF
export FREEHAND_BASE_URL=
export FREEHAND_API_KEY=
export FREEHAND_MODEL=
# reasoning effort for this session, among those the model takes (none: thinking off)
export FREEHAND_MODEL_REASONING_EFFORT=high
export FREEHAND_HOME=\$HOME/.freehand
mkdir -p \${FREEHAND_HOME} && echo '{"gateway": {"api_base": "'\${FREEHAND_BASE_URL}'", "api_key_env": "GATEWAY_API_KEY"}, "model": "'\${FREEHAND_MODEL}'", "reasoning_effort": "'\${FREEHAND_MODEL_REASONING_EFFORT}'","compaction":{"enabled":true,"threshold_tokens":200000,"reserve_tokens":16384,"keep_recent_tokens":20000}}' > \${FREEHAND_HOME}/config.json
alias freehand="GATEWAY_API_KEY=\${FREEHAND_API_KEY} freehand"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx --no-same-owner -C ${installPath}/bin/ && chmod +x ${installPath}/bin/${binary}"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/Freehand/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
