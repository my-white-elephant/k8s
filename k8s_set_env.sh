#!/bin/bash
# wcq @ 2021.11.4

step=1
##################### fun #####################
fun_version()
{
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "kubeadm version"
    tput sgr0
    kubeadm version

    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "kubectl version"
    tput sgr0
    kubectl version --client

    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "kubelet version"
    tput sgr0
    kubelet --version
}

fun_check_iptable()
{
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "set br_netfilter"
    tput sgr0

    # load mode
    sudo modprobe br_netfilter

    #
    sudo echo -e "br_netfilter" > /etc/modules-load.d/k8s.conf

    
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "set iptable"
    tput sgr0
    sudo echo -e "net.bridge.bridge-nf-call-ip6tables = 1" >  /etc/sysctl.d/k8s.conf
    sudo echo -e "net.bridge.bridge-nf-call-iptables = 1"  >> /etc/sysctl.d/k8s.conf

    sudo sysctl --system > /dev/null
}

fun_check_port()
{
    # master-node
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "check master port"
    tput sgr0
    ss sport -l eq 6443  |grep -v "Address"
    ss sport -l eq 2379  |grep -v "Address"
    ss sport -l eq 2380  |grep -v "Address"
    ss sport -l eq 10250 |grep -v "Address"
    ss sport -l eq 10251 |grep -v "Address"
    ss sport -l eq 10252 |grep -v "Address"


    # node
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "check node port"
    tput sgr0
    ss sport -l eq 10250 |grep -v "Address"
    ss sport -l ge 30000 sport le 32767 |grep -v "Address"
}

fun_off_swap()
{
    tput setaf 3
    printf 'step%-2s %-50s\n' $((step++)) "off swap"
    tput sgr0

    # on
    #sudo swapon -a
    # off
    sudo swapoff -a

    #free -h
}

fun_download_kubeadm_images()
{
    tput setaf 2
    read -p "Are you sure to download images? [y/*n] " input
    tput sgr0
    case $input in
	y) ;;
	*)   exit 0 ;;
    esac

    for line in `kubeadm config images list`
    do
	line=`echo $line | sed -e 's#k8s.gcr.io/##g'`
	kube_image_list=(${kube_image_list[@]} $line)
    done

    for image in ${kube_image_list[@]}
    do
	if ! [[ $image =~ "coredns" ]];then
	    image=clay2019/$image
	else
	    image=`echo $image |sed -e 's#:v#:#g'`
	fi

	tput setaf 3
	printf 'step%-2s %-50s\n' $((step++)) "docker pull $image"
	tput sgr0
	
	docker pull $image
    done

    for image in ${kube_image_list[@]}
    do
	if ! [[ $image =~ "coredns" ]];then
	    tag_image=k8s.gcr.io/$image
	    image=clay2019/$image
	else
	    tag_image=k8s.gcr.io/$image
	    image=`echo $image |sed -e 's#:v#:#g'`
	fi

	tput setaf 3
	printf 'step%-2s %-50s\n' $((step++)) "docker mv $image -> $tag_image"
	tput sgr0

	docker tag $image $tag_image
	docker image rm $image
    done
}

##################### main #####################
fun_version

fun_check_iptable
fun_check_port
fun_off_swap

fun_download_kubeadm_images
