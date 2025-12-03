# Docker Container Security Examples

This repository provides **working examples of Seccomp and AppArmor** in Docker, demonstrating how to add **process-level security** to containers.

* **Seccomp**: restricts which syscalls a container can execute.
* **AppArmor**: limits file access and capabilities for container processes.

### **Usage**

1. **Seccomp example**:

```bash
docker run --rm --security-opt seccomp=seccomp.json alpine echo "Hello Seccomp"
```

2. **AppArmor example**:

```bash
sudo apparmor_parser -r -W my-apparmor-profile
docker run --rm --security-opt apparmor=my-apparmor-profile alpine sh -c "echo Hello AppArmor > /tmp/testfile"
```

3. **Combine both**:

```bash
docker run --rm \
  --security-opt seccomp=seccomp.json \
  --security-opt apparmor=my-apparmor-profile \
  alpine sh -c "echo Hello Both > /tmp/testfile"
```

> These examples show **how to safely limit syscalls and file access** in containers for security demonstrations.