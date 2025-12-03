## **1. Key Differences: AppArmor vs Seccomp**

| Feature                 | Seccomp                                  | AppArmor                                      |
| ----------------------- | ---------------------------------------- | --------------------------------------------- |
| **Focus**               | System calls (kernel interface)          | File system access, capabilities, paths       |
| **Granularity**         | Syscall level (e.g., open, socket, fork) | File and directory paths, executable access   |
| **Purpose**             | Limit kernel interactions                | Limit container access to host resources      |
| **Profile format**      | JSON                                     | Custom AppArmor syntax                        |
| **Default approach**    | Allow some, deny others                  | Deny all unless explicitly allowed            |
| **Action on violation** | Return error, kill process, or log       | Block access (enforce mode) or log (complain) |
| **Kernel support**      | Linux only                               | Linux only                                    |

**In short:**

* **Seccomp** → “Which kernel syscalls are allowed?”
* **AppArmor** → “Which files, directories, and capabilities can this container access?”

They complement each other, because even if a container can make a syscall, AppArmor can prevent it from reaching sensitive host files.

---

## **2. When to Use Both**

Using both **together** is considered **defense in depth**:

1. **Seccomp** protects the **system call interface**:

   * Prevents containers from doing dangerous operations like creating new processes, opening raw sockets, or ptracing other processes.
   * Example: Blocks `execve` for unauthorized binaries.

2. **AppArmor** protects the **host file system and capabilities**:

   * Prevents containers from reading sensitive files like `/etc/shadow` or `/var/lib/docker`.
   * Restricts network or system capabilities (like `CAP_SYS_ADMIN`) that a container shouldn’t need.

3. **Combined Effect**:

   * A container can’t make dangerous syscalls **and** it can’t access sensitive files.
   * Reduces risk if an attacker compromises the container—they are limited in both kernel and file system scope.

---

## **3. Example Scenario**

Suppose you run a container that processes uploaded images:

* **Without restrictions**:

  * The container could theoretically open network sockets, delete host files, or fork unlimited processes if compromised.

* **Seccomp-only**:

  * Blocks dangerous syscalls (`fork`, `ptrace`, `socket`) but doesn’t stop it from reading host files like `/etc/passwd`.

* **AppArmor-only**:

  * Prevents access to host files but doesn’t stop the container from making syscalls like `ptrace` or `clone` to escape.

* **Seccomp + AppArmor**:

  * Container can only use safe syscalls **and** only access files/paths explicitly allowed.
  * Much harder to escape or compromise the host.

---

## **4. How to Apply Both in Docker**

```bash
docker run --rm \
  --security-opt seccomp=seccomp.json \
  --security-opt apparmor=my-apparmor-profile \
  alpine sh -c "echo Hello Seccomp+AppArmor > /tmp/testfile"
```

* **Seccomp** ensures only allowed syscalls run.
* **AppArmor** ensures only allowed files and capabilities are accessed.

---

### ✅ **Summary**

* **Use Seccomp** to reduce kernel-level attack surface.
* **Use AppArmor** to restrict container access to files and host resources.
* **Use both together** for maximum containment and security.