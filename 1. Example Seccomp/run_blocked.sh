#!/bin/bash
docker run --rm --security-opt seccomp=seccomp.json alpine ping 127.0.0.1
