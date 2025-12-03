## **1. What is Seccomp?**

**Seccomp** (short for **Secure Computing Mode**) is a Linux kernel feature that allows a process to **restrict the system calls it can make**.

* System calls (syscalls) are how programs ask the kernel to do things like read files, open sockets, fork processes, or allocate memory.
* Seccomp acts like a **filter**: it can allow, block, or take custom actions when a process tries to make a syscall.
* Docker uses it to **contain containers**, limiting what syscalls a containerized process can execute to reduce attack surface.

---

### **Key Points about Seccomp**

1. **Profiles are JSON files** that define rules.
2. **Default action**: what to do if a syscall isn’t explicitly allowed.
3. **Architectures**: seccomp rules apply to specific CPU architectures (e.g., `x86_64`).
4. **Syscalls section**: lists syscalls to allow or block. Each syscall can have a specific action.

---

## **2. Example Seccomp Profile**

Here’s an example profile:

```json
{
  "defaultAction": "SCMP_ACT_ERRNO",
  "architectures": ["SCMP_ARCH_X86_64"],
  "syscalls": [
    {
      "names": ["read", "write", "exit", "sigreturn"],
      "action": "SCMP_ACT_ALLOW"
    },
    {
      "names": ["rt_sigaction", "rt_sigprocmask"],
      "action": "SCMP_ACT_ALLOW"
    }
  ]
}
```

---

### **3. Detailed Explanation**

#### **a) defaultAction**

```json
"defaultAction": "SCMP_ACT_ERRNO"
```

* This sets the **default behavior for all syscalls not listed**.
* `SCMP_ACT_ERRNO` → The kernel will block the syscall and return an error (`errno`) to the process.
* Other options:

  * `SCMP_ACT_ALLOW` → allow by default
  * `SCMP_ACT_KILL` → kill the process if a forbidden syscall is called

In this profile, **any syscall not explicitly listed is blocked**.

---

#### **b) architectures**

```json
"architectures": ["SCMP_ARCH_X86_64"]
```

* Limits the profile to 64-bit Intel/AMD architecture.
* If the container runs on a different CPU (e.g., ARM), this profile won’t apply.

---

#### **c) syscalls**

```json
"syscalls": [
    {
      "names": ["read", "write", "exit", "sigreturn"],
      "action": "SCMP_ACT_ALLOW"
    },
    {
      "names": ["rt_sigaction", "rt_sigprocmask"],
      "action": "SCMP_ACT_ALLOW"
    }
]
```

* Each entry defines a **set of syscalls and the action to take**.
* Here, we explicitly allow a minimal set:

| Syscall          | What it does                         |
| ---------------- | ------------------------------------ |
| `read`           | Read data from files, sockets, etc.  |
| `write`          | Write data to files, stdout, sockets |
| `exit`           | Exit a process cleanly               |
| `sigreturn`      | Return from a signal handler         |
| `rt_sigaction`   | Set up a signal handler              |
| `rt_sigprocmask` | Block/unblock signals                |

All other syscalls are blocked (`SCMP_ACT_ERRNO`).

---

### **4. What This Profile Does in Practice**

1. The container can **do basic I/O** (read/write).
2. The container can **handle signals**.
3. The container **cannot open sockets**, fork new processes, or access files beyond what the allowed syscalls permit.
4. Any syscall outside this list will **fail with an error**, preventing potential exploits.

---

### **5. Why Use a Custom Profile?**

* **Security**: Only allow what your container actually needs.
* **Containment**: Prevent attackers from escaping the container via dangerous syscalls.
* **Audit/Control**: You can see exactly what syscalls your app is allowed to use.
