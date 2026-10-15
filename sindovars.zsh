#!/bin/zsh

export sindo_dir="${${(%):-%N}:A:h}"

version=$(cat ${sindo_dir}/VERSION)
export CLASSPATH=${CLASSPATH}:$sindo_dir/JSindo/jar/JSindo-${version}_fat.jar

export PATH=$PATH:$sindo_dir/script:$sindo_dir/FSindo/bin
export SINDO_RSH=ssh
