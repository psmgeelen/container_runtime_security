#!/bin/bash
docker run --rm \
  --security-opt seccomp=seccomp.json \
  --security-opt apparmor=my-apparmor-profile \
  alpine sh -c "echo Hello Both > /tmp/testfile"
