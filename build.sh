#!/bin/bash
# wcq @ 2021.11.4

step=1
##################### fun #####################
fun_set_kubeadm()
{
    kubeadm config print init-defaults --component-configs KubeProxyConfiguration,KubeletConfiguration > kubeadm.yaml

    #mip="101.34.231.2" #公网ip
    mip="10.0.16.5"     #内网ip
    #tput setaf 2
    #read -p "input master ip: " mip
    #tput sgr0
    
    # set-master-ip
    sed -i "/advertiseAddress:/ c\  advertiseAddress: $mip" kubeadm.yaml

    # modify-master-hostname
    #hostnamectl set-hostname ubt
    #systemctl daemon-reload

    # set-master-hostname
    mhost=`uname -n`
    sed -i "/name: node/ c\  name: $mhost" kubeadm.yaml

    # set-kubelet group-type = cgroupfs
    sed -i "/cgroupDriver:/ c\cgroupDriver: cgroupfs" kubeadm.yaml

    # set-kubernetes version
    sed -i "/kubernetesVersion:/ c\kubernetesVersion: 1.22.3" kubeadm.yaml
}

fun_kubeadm_init()
{
    #
    apt install -y socat
    apt install -y conntrack

    
    #
    kubeadm init --config kubeadm.yaml

    # set kubectl cfg
    mkdir -p $HOME/.kube
    sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
    sudo chown $(id -u):$(id -g) $HOME/.kube/config

    # set master 去除master标签和污点 -- 非必选, 只有master节点也是node节点的时候才需要
    kubectl label node $mhost node-role.kubernetes.io/master-
    kubectl taint node $mhost node-role.kubernetes.io/master:NoSchedule-
}

fun_install_calico()
{
    curl https://docs.projectcalico.org/manifests/calico.yaml -O
    kubectl apply -f calico.yaml
}

fun_join()
{
    kubeadm join 10.0.16.5:6443 --token abcdef.0123456789abcdef \
	    --discovery-token-ca-cert-hash sha256:86a34a7ef17de2ddab2ac5a40db9adbdad8b93c2bcfc9eb1806b621d346456f8
}

##################### main #####################
fun_set_kubeadm

fun_kubeadm_init

fun_install_calico

# fun_join
