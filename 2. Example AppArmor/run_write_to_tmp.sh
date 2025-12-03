#!/bin/bash
sudo apparmor_parser -r -W my-apparmor-profile
docker run --rm --security-opt apparmor=my-apparmor-profile alpine sh -c "echo Hello AppArmor > /tmp/testfile"
