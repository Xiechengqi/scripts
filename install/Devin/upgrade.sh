#!/usr/bin/env bash

#
# 2026/12/03
# xiechengqi
# Upgrade Devin Cli
#

source /etc/profile
BASEURL="https://install.xiecq.top"
source <(curl -SsL $BASEURL/tool/common.sh)

BASEPATH=`dirname $(readlink -f ${BASH_SOURCE[0]})` && cd $BASEPATH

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
[ ".${version}" = "." ] || [ ".${version}" = ".null" ] && ERROR "Could Not Get Latest Version ..."
INFO "Latest Version: ${version}"
INFO "Current Version: $(${binary} --version)"
EXEC "sleep 5"

installPath="/data/${serviceName}"
downloadUrl="https://static.devin.ai/cli/${version}/devin-${version}-x86_64-unknown-linux.tar.gz"

# check
ps -ef | grep -v grep | grep -v upgrade.sh | grep ${binary} && ERROR "${serviceName} Is Running, Can Not Upgrade ..."

# backup
INFO "rm -f -v ${installPath}/src.bak && mv -v ${installPath}/src ${installPath}/src.bak" && rm -f -v ${installPath}/src.bak && mv -v ${installPath}/src ${installPath}/src.bak
EXEC "mkdir -p ${installPath}/src"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx -C ${installPath}/src/"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/src/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
}

main $@
