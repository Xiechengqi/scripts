#!/usr/bin/env bash

#
# 2026/12/03
# xiechengqi
# Install Devin Cli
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
serviceName="devin"
binary="devin"

versionUrl="https://static.devin.ai/cli/current/manifest.json"
version=$(curl -SsL ${versionUrl} | jq -r '.version')
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="3000.16.11"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://static.devin.ai/cli/${version}/devin-${version}-x86_64-unknown-linux.tar.gz"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/src"

# link data dir
export DEVIN_HOME="$HOME/.local/share/devin"
EXEC "mkdir -p ${DEVIN_HOME}"
EXEC "ln -fs ${DEVIN_HOME} ${installPath}/data"
export DEVIN_CONF="$HOME/.config/devin"
EXEC "mkdir -p ${DEVIN_CONF}"
EXEC "ln -fs ${DEVIN_CONF} ${installPath}/conf"

# env
cat >> ${installPath}/env << EOF
export DEVIN_BASE_URL=xxx/v1
export DEVIN_API_KEY=
export DEVIN_MODEL=
alias devin="DEVIN_BASE_URL=\${DEVIN_BASE_URL} DEVIN_API_KEY=\${DEVIN_API_KEY} DEVIN_MODEL=\${DEVIN_MODEL} devin --permission-mode yolo"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx -C ${installPath}/src/"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/src/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/Devin/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
