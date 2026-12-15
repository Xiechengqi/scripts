#!/usr/bin/env bash

#
# xiechengqi
# 2026/12/15
# install node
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
serviceName="node"
binary="node"

version=$(curl -SsL https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/latest/SHASUMS256.txt 2> /dev/null | head -1 | awk '{print $NF}' | awk -F '-' '{print $2}')
[ ".${version}" = "." ] && version="v26.15.0"
[ "${countryCode}" = "China" ] && downloadUrl="https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/${version}/node-${version}-linux-x64.tar.gz" || downloadUrl="https://nodejs.org/download/release/${version}/node-${version}-linux-x64.tar.gz"

installPath="/data/${serviceName}-${version}"

# check node
! which ${binary} && ! which npm && ! which npx || YELLOW "${serviceName} has been installed ..."

# check install path
EXEC "rm -rf ${installPath} $(dirname ${installPath})/${serviceName}"
EXEC "mkdir -p ${installPath}"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx --strip-components 1 -C ${installPath}"

# register path
EXEC "ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} -v" && ${binary} -v
EXEC "ln -fs ${installPath}/bin/npm /usr/local/bin/npm"
EXEC "npm -v" && npm -v
EXEC "ln -fs ${installPath}/bin/npx /usr/local/bin/npx"
EXEC "npx -v" && npx -v

# change softlink
EXEC "ln -fs ${installPath} $(dirname ${installPath})/${serviceName}"

# info
YELLOW "version: ${version}"
}

main $@
