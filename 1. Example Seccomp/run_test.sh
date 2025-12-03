#!/bin/bash
docker run --rm --security-opt seccomp=seccomp.json alpine echo "Hello Seccomp"
