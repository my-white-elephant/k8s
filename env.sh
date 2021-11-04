#!/bin/bash
# wcq @ 2021.11.4

##################### fun #####################
fun_version()
{
    kubeadm version
    kubectl version
    kubelet --version
}

fun_check_iptable()
{
    # load mode
    sudo modprobe br_netfilter

    #
    `cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
br_netfilter
EOF`

    `cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
EOF`

    sudo sysctl --system > /dev/null
}

fun_check_port()
{
    # master-node
    echo -e "master-node"
    ss sport -l eq 6443  |grep -v "Address"
    ss sport -l eq 2379  |grep -v "Address"
    ss sport -l eq 2380  |grep -v "Address"
    ss sport -l eq 10250 |grep -v "Address"
    ss sport -l eq 10251 |grep -v "Address"
    ss sport -l eq 10252 |grep -v "Address"


    # node
    echo -e "node"
    ss sport -l eq 10250 |grep -v "Address"
    ss sport -l ge 30000 sport le 32767 |grep -v "Address"
}

fun_off_swap()
{
    # on
    #sudo swapon -a
    # off
    sudo swapoff -a

    free -h
}
##################### main #####################
# fun_version

fun_check_iptable 

fun_check_port 

fun_off_swap 
