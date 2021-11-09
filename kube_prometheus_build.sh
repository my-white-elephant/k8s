#!/bin/bash
# wcq @ 2021.11.4

step=1
##################### fun #####################
fun_download()
{
    git clone --branch v0.9.0 https://github.com/prometheus-operator/kube-prometheus.git kube-prometheus
    cd kube-prometheus
}

fun_mirror_image()
{
    # 这里直接替换image镜像源
    sed -i 's#k8s.gcr.io/kube-state-metrics#docker.io/clay2019#g' manifests/kube-state-metrics-deployment.yaml
    sed -i 's#k8s.gcr.io/prometheus-adapter#docker.io/clay2019#g' manifests/prometheus-adapter-deployment.yaml
}

fun_check_kubelet()
{
    echo -e "webhook status: "
    cat /var/lib/kubelet/config.yaml  |grep -A 1 authorization:
    cat /var/lib/kubelet/config.yaml  |grep -A 5 authentication: | grep -A 3 webhook:
}
	
##################### main #####################

fun_download
fun_mirror_image
fun_check_kubelet

#
kubectl create -f manifests/setup
# 这行命令只是为了保证 manifests/setup已安装完毕
until kubectl get servicemonitors --all-namespaces ; do date; sleep 1; echo ""; done
kubectl create -f manifests/
