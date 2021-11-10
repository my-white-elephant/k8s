#!/bin/bash
# wcq @ 2021.11.4

step=1
##################### fun #####################
fun_create_ingress_controller()
{
    curl -L https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.0.4/deploy/static/provider/cloud/deploy.yaml > ingress-nginx.yaml
    # 这里直接替换image镜像源
    sed -i 's#k8s.gcr.io/ingress-nginx#docker.io/clay2019#g' ingress-nginx.yaml

    # 去除sha的校验
    sed -i 's#@sha256:*.# \##g' ingress-nginx.yaml

    # Service.type = Nodeport
    sed -i 's#type: LoadBalancer#type: NodePort#g' ingress-nginx.yaml
    
    # apply
    kubectl apply -f ingress-nginx.yaml
}

fun_create_ingress()
{
    # 创建yaml文件
    
    
    # apply
    kubectl apply -f ingress.yaml    
}
##################### main #####################
fun_create_ingress_controller

fun_create_ingress
