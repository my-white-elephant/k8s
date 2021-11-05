#!/bin/bash
# wcq @ 2021.11.4

step=1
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

fun_download_kubeadm_images()
{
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

fun_install_calico()
{
    curl https://docs.projectcalico.org/manifests/calico.yaml -O
    kubectl apply -f calico.yaml
}

##################### main #####################
# fun_version

#fun_check_iptable
#fun_check_port
#fun_off_swap

#fun_download_kubeadm_images

#fun_install_calico

#kubeadm init --config kubeadm.yaml
#mkdir -p $HOME/.kube
#sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
#sudo chown $(id -u):$(id -g) $HOME/.kube/config
