# servarr-azure-k8s
Lab Servarr deployment on Azure

### Notes on k3s install
Copy the kubeconfig and put in under ~/.kube/config
```
export KUBECONFIG=~/.kube/config
k3s kubectl config view --raw > "$KUBECONFIG"
chmod 600 "$KUBECONFIG"
```
Put in ~/.bashrc to persist on reboot
```
export KUBECONFIG=~/.kube/config
```
