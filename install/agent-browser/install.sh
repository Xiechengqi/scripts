#!/usr/bin/env bash

#
# 2026/12/15
# xiechengqi
# Install agent-browser
# https://github.com/vercel-labs/agent-browser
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
serviceName="agent-browser"
binary="agent-browser"

versionUrl="https://api.github.com/repos/vercel-labs/agent-browser/releases/latest"
[ "${countryCode}" = "China" ] && versionUrl="${GITHUB_PROXY}/${versionUrl}"
version=$(curl -SsL ${versionUrl} | jq -r .tag_name)
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="v0.45.1"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://github.com/vercel-labs/agent-browser/releases/download/${version}/agent-browser-linux-musl-x64"
[ "${countryCode}" = "China" ] && downloadUrl="${GITHUB_PROXY}/${downloadUrl}"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/bin"

# download tarball
EXEC "curl -SsL ${downloadUrl} -o ${installPath}/bin/${binary} && chmod +x ${installPath}/bin/${binary}"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/agent-browser/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"

}

main $@
