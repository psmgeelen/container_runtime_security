## **1. What is AppArmor?**

**AppArmor** (Application Armor) is a **Linux kernel security module** that restricts what programs can do, focusing on **file system access and capabilities** rather than syscalls.

* Think of AppArmor as a **set of rules for each application**: which files it can read/write/execute, which network actions it can take, etc.
* It uses **profiles** to enforce rules, which can be **enforced** (active blocking) or **complain** (log only) mode.
* Docker can apply AppArmor profiles to containers for **fine-grained access control**, limiting what the container can touch on the host.

---

### **Key Points about AppArmor**

1. AppArmor **protects files, directories, and capabilities**, not individual syscalls (Seccomp does that).
2. Profiles are **path-based**: they specify which paths a process can access.
3. You can also control **capabilities** like `CAP_NET_ADMIN` or `CAP_SYS_PTRACE`.
4. Profiles can inherit from others and can be in **enforce** or **complain** mode.

---

## **2. Example AppArmor Profile**

Here’s a simple example `my-apparmor-profile`:

```
profile my-apparmor-profile flags=(attach_disconnected) {

  # Allow executing /bin/sh
  /bin/sh ix,

  # Allow read/write in /tmp
  #/tmp/** rw,

  # Allow read/write to /dev/null
  /dev/null rw,
}

```

---

### **3. Detailed Explanation**

#### **a) Profile Declaration**

```
profile my-apparmor-profile flags=(attach_disconnected) {
```

* `profile my-apparmor-profile` → Name of the profile.
* `flags=(attach_disconnected)` → Allows the profile to attach to a process that may not be connected to a terminal (common in containers).

---

#### **b) Default Deny**

```
deny /**;
```

* Denies access to **all files and directories** on the system by default.
* This is a **security-first approach**: everything is blocked unless explicitly allowed.

---

#### **c) Allowed Paths**

```
/bin/sh ix,
```

* `ix` → allow **inherit and execute**.
* This lets the container run `/bin/sh` but doesn’t give write access.

```
/tmp/** r,
```

* `r` → allow **read** access to all files under `/tmp`.

```
/dev/null rw,
```

* `rw` → allow **read and write** to `/dev/null`.

> Everything else is blocked.

---

### **4. Loading and Applying the Profile**

1. **Load the profile into the kernel**:

```bash
sudo apparmor_parser -r -W my-apparmor-profile
```

* `-r` → replace existing profile if it exists
* `-W` → warn on syntax issues

2. **Run a Docker container with the profile**:

```bash
docker run --rm --security-opt apparmor=my-apparmor-profile alpine sh -c "echo Hello > /tmp/testfile"
```

* Can write to `/tmp` because it’s allowed.
* Accessing `/etc/passwd` would fail because of the default deny.

---

### **5. Combining AppArmor with Seccomp**

You can use **both together** for defense in depth:

* **Seccomp** → restrict system calls (kernel level).
* **AppArmor** → restrict file system access and capabilities.

```bash
docker run --rm \
  --security-opt seccomp=seccomp.json \
  --security-opt apparmor=my-apparmor-profile \
  alpine sh -c "echo Hello Both > /tmp/testfile"
```

* `Seccomp` blocks dangerous syscalls like `socket` or `fork`.
* `AppArmor` blocks access to files outside `/tmp`.

---

### **6. Why Use AppArmor?**

1. **File system containment** → prevents containers from reading or writing sensitive host files.
2. **Capability restriction** → prevents privilege escalation.
3. **Fine-grained control** → each container can have a custom profile.
4. **Defense in depth** → combined with Seccomp, makes your container more secure.
