# JViewer Launcher & Floppy Stub (Tyan S5512 BMC)

This directory contains a standalone launcher (`run-jviewer.sh`) and a JNI stub (`stub.c`) for running the AMI MegaRAC JViewer KVM console from a **Tyan S5512 BMC** without needing Java Web Start (`javaws`).

Because modern Linux environments often lack the legacy native floppy redirection library (or run into `UnsatisfiedLinkError` / compatibility crashes with AMI's bundled binary), `stub.c` compiles into a dummy `libjavafloppywrapper.so` that satisfies the JVM's JNI calls safely.

## Prerequisites

- **JDK** (including `javac` and JNI headers under `include/` and `include/linux/`)
- **GCC** (`gcc`)
- **Bash** and standard GNU utilities (`sed`, `readlink`)
- Network access to your Tyan S5512 BMC web UI

---

## 1. Getting `JViewer.jar` from the Tyan S5512 BMC

1. Log in to the Tyan S5512 BMC web interface (e.g., `https://<BMC_IP>` or `http://<BMC_IP>`).
2. Navigate to **Remote Control** → **Console Redirection** and click **Java Console** (or **Launch Console**) to download the `jviewer.jnlp` file.
3. Open `jviewer.jnlp` in a text editor and look for the `<resources>` section. You will see a `codebase` URL and a `<jar href="..."/>` entry pointing to `JViewer.jar` (typically under `/Java/release/JViewer.jar`).
4. Download `JViewer.jar` directly from the BMC using `curl` (replace `<BMC_IP>` and the path if your firmware version differs):

   ```bash
   # For the Tyan S5512 the web interface provides an unsupported protocol for https, so we get the http version.
   curl -o JViewer.jar "http://<BMC_IP>/Java/release/JViewer.jar"
   ```
  
## 2. Build libjavafloppywrapper shim NOP (Possibly optional)

Under some Linux distributions/java configurations we get an UnsatisfiedLinkError for libjavafloppywrapper which breaks the KVM, instead we build a stub to bypass this with a NOP

```bash
  gcc -shared -fPIC \
    -I"$JAVA_HOME/include" \
    -I"$JAVA_HOME/include/linux" \
    -o libjavafloppywrapper.so \
    stub.c
```

## 3. Running

Make sure JViewer.jar, libjavafloppywrapper.so, and your downloaded jviewer.jnlp are in the current directory.

Get the current `jviewer.jnlp` from your management web UI -> Remote Control -> Console Redirection -> Java Console.

Some web browsers may refuse to download the `jviewer.jnlp`, but Firefox typically works.

```bash
  chmod +x run-jviewer.sh
  ./run-jviewer.sh jviewer.jnlp
```
