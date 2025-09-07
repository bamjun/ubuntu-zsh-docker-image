#!/bin/bash

VERSION="${1:-1.0}"  # 인자 없으면 기본값 1.0
IMAGE_NAME="bamjunee/ubuntu-zsh"

docker build -t $IMAGE_NAME:$VERSION .
docker tag $IMAGE_NAME:$VERSION $IMAGE_NAME:latest

docker push $IMAGE_NAME:$VERSION
docker push $IMAGE_NAME:latest
