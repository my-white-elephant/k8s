#!/bin/bash

# ****************** env ******************
INSTALL_DIR=/usr/local/bin
sudo mkdir -p $INSTALL_DIR

DOWN_DIR=$(pwd)/$(dirname $0)/down_dir
mkdir -p $DOWN_DIR

step=1
# ****************** fun ******************
fun_act()
{
    cd $DOWN_DIR
    
    # 依赖CNI插件
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "tar cni"
    tput sgr0

    sudo mkdir -p /opt/cni/bin
    sudo tar -C /opt/cni/bin -xzf cni-plugins-*

    # 依赖crictl
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "tar crictl"
    tput sgr0

    sudo tar -C $INSTALL_DIR -xzf crictl-*

    # kubeadm, kubelet, kubectl
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "cp kubeadm, kubelet, kubectl"
    tput sgr0

    sudo cp kubeadm $INSTALL_DIR
    sudo cp kubelet $INSTALL_DIR
    sudo cp kubectl $INSTALL_DIR
    sudo chmod +x $INSTALL_DIR/kubeadm
    sudo chmod +x $INSTALL_DIR/kubelet
    sudo chmod +x $INSTALL_DIR/kubectl

    # 添加kubelet系统服务
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "add kubelet.service"
    tput sgr0

    cat kubelet.service | sed "s:/usr/bin:${INSTALL_DIR}:g" | sudo tee /etc/systemd/system/kubelet.service > /dev/null

    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "add kubeadm.conf"
    tput sgr0

    sudo mkdir -p /etc/systemd/system/kubelet.service.d
    cat kubeadm.conf | sed "s:/usr/bin:${INSTALL_DIR}:g" | sudo tee /etc/systemd/system/kubelet.service.d/10-kubeadm.conf > /dev/null

    # 激活并启动kubelet
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "systemctl kubelet"
    tput sgr0

    sudo systemctl enable --now kubelet
}

fun_download_files_from_google()
{
    cd $DOWN_DIR
    
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "download -- cni"
    tput sgr0
    CNI_VERSION="v0.8.2"
    ARCH="amd64"
    curl -L "https://github.com/containernetworking/plugins/releases/download/${CNI_VERSION}/cni-plugins-linux-${ARCH}-${CNI_VERSION}.tgz"

    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "download -- crictl"
    tput sgr0
    CRICTL_VERSION="v1.17.0"
    ARCH="amd64"
    curl -L "https://github.com/kubernetes-sigs/cri-tools/releases/download/${CRICTL_VERSION}/crictl-${CRICTL_VERSION}-linux-${ARCH}.tar.gz"


    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "download -- kubeadm, kubelet, kubectl"
    tput sgr0
    RELEASE=v1.22.3
    ARCH="amd64"
    sudo curl -L --remote-name-all https://storage.googleapis.com/kubernetes-release/release/${RELEASE}/bin/linux/${ARCH}/{kubeadm,kubelet,kubectl}

    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "downlaod -- kubelet.service "
    tput sgr0
    RELEASE_VERSION="v0.4.0"
    curl -sSL "https://raw.githubusercontent.com/kubernetes/release/${RELEASE_VERSION}/cmd/kubepkg/templates/latest/deb/kubelet/lib/systemd/system/kubelet.service" > kubelet.service
    
    tput setaf 3
    printf 'step%-2s %-20s\n' $((step++)) "download -- kubeadm.conf"
    tput sgr0
    curl -sSL "https://raw.githubusercontent.com/kubernetes/release/${RELEASE_VERSION}/cmd/kubepkg/templates/latest/deb/kubeadm/10-kubeadm.conf" > kubeadm.conf
}

# ****************** main ******************

# 下载所需文件
#fun_download_files_from_google

# 执行安装
fun_act
