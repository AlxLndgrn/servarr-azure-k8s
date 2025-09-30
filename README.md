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

### Join agent/worker nodes
```
curl -sfL https://get.k3s.io | K3S_URL=https://myserver:6443 K3S_TOKEN=mynodetoken sh -
```

### Label worker nodes
```
kubectl label node <worker-node-name> node-role.kubernetes.io/worker=true
```

### Traefik HelmChartConfig
Schedule Traefik to run on worker nodes only.  
Place file in /var/lib/rancher/k3s/server/manifests/traefik-config.yaml (applies automatically)
```
apiVersion: helm.cattle.io/v1
kind: HelmChartConfig
metadata:
  name: traefik
  namespace: kube-system
spec:
  valuesContent: |-
    ports:
      web:
        nodePort: 30080
      websecure:
        nodePort: 30443
    nodeSelector:
      node-role.kubernetes.io/worker: "true"
```

### ServiceLB
(Optional) Expose LoadBalancer Service only on specific nodes by adding the following label to the node:
```
kubectl label node <worker-node-name> svccontroller.k3s.cattle.io/enablelb=true
```

### Notes on Terraform
The main resources provisioned are vnet, subnet for VMs, subnet for bastion, bastion + control-plane- and worker-VM.  
An Azure Load Balancer is put in front of the cluster, pointing to the cluster worker backend pool. The IngressController listens on ports 30080(http)/30443(https), we assign load balancer rules on corresponding ports 80 and 443 ponting to the correct backend ports. Since traffic via the load balancer retains its source IP we need to create a Network Security Group which allows traffic on ports 30080 and 30443. We associate this NSG to the cluster subnet and cluster worker NICs.
