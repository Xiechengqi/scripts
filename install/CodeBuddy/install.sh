#!/usr/bin/env bash

#
# 2026/12/15
# xiechengqi
# Install CodeBuddy Cli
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
serviceName="codebuddy"
binary="codebuddy"

versionUrl="https://acc-1258344699.cos.accelerate.myqcloud.com/@tencent-ai/codebuddy-code/releases/latest"
version=$(curl -SsL ${versionUrl} 2> /dev/null)
[ ".${version}" != "." ] && [ ".${version}" != ".null" ] && version="2.191.1"
INFO "version: ${version}"

installPath="/data/${serviceName}"
downloadUrl="https://acc-1258344699.cos.accelerate.myqcloud.com/@tencent-ai/codebuddy-code/releases/download/${version}/codebuddy-code_Linux_x86_64.tar.gz"

# check
which ${binary} &> /dev/null && YELLOW "${binary} has been installed, please remove $(which ${binary}) first ..." && return 0

# check install path
EXEC "rm -rf ${installPath}"
EXEC "mkdir -p ${installPath}/bin"

# link data dir
export CODEBUDDY_HOME="$HOME/.codebuddy"
EXEC "mkdir -p ${CODEBUDDY_HOME}"
EXEC "ln -fs ${CODEBUDDY_HOME} ${installPath}/data"

# env
cat >> ${installPath}/env << EOF
export CODEBUDDY_BASE_URL=https://xxx/v1
export CODEBUDDY_API_KEY=xxx
export CODEBUDDY_MODEL=
[ ".\${CODEBUDDY_MODEL}" != "." ] && export CODEBUDDY_MODEL_OPT="--model \${CODEBUDDY_MODEL}"
alias codebuddy="CODEBUDDY_IS_SANDBOX=1 CODEBUDDY_API_KEY=\${CODEBUDDY_API_KEY} CODEBUDDY_BASE_URL=\${CODEBUDDY_BASE_URL} codebuddy -y \${CODEBUDDY_MODEL_OPT}"
EOF
EXEC "chmod 600 ${installPath}/env"
INFO "sed -i \"\#${installPath}/env#d\" $HOME/.profile" && sed -i "\#${installPath}/env#d" $HOME/.profile && EXEC "echo 'source ${installPath}/env' >> $HOME/.profile"

# download tarball
EXEC "curl -SsL ${downloadUrl} | tar zx -C ${installPath}/bin/ && chmod +x ${installPath}/bin/${binary}"

# register bin
EXEC "rm -f -v /usr/local/bin/${binary} && ln -fs ${installPath}/bin/${binary} /usr/local/bin/${binary}"
EXEC "${binary} --version" && ${binary} --version

# upgrade script
EXEC "curl -SsL ${BASEURL}/install/CodeBuddy/upgrade.sh -o ${installPath}/upgrade.sh && chmod +x ${installPath}/upgrade.sh"

# info
YELLOW "${serviceName} version: ${version}"
YELLOW "install: ${installPath}"
YELLOW "env: ${insatllPath}/env"
cat ${installPath}/env

}

main $@
