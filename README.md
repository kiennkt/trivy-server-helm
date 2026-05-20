# trivy-server Helm Chart

Trivy vulnerability scanner chạy ở chế độ server, hỗ trợ multi-pod HA với shared DB cache qua RWX PVC.

## Kiến trúc

```
GitHub Runners
      │
      ▼
K8s Service (LoadBalancer :4954)
      │
      ├── Trivy Pod 1 ──┐
      ├── Trivy Pod 2 ──┼── PVC (RWX) /var/cache/trivy
      └── Trivy Pod N ──┘        ▲
                                 │
                         CronJob (mỗi 12h)
                         download-db-only
```

- **Pods**: chạy `--skip-db-update`, chỉ đọc DB từ shared PVC
- **CronJob**: người duy nhất write DB vào PVC, tránh race condition

## Prerequisites

- StorageClass hỗ trợ `ReadWriteMany` (SeaweedFS CSI, NFS, CephFS)
- LoadBalancer controller (MetalLB hoặc cloud LB)

## Cài đặt

```bash
# Lần đầu — cần download DB trước khi pods nhận traffic
helm install trivy-server . \
  --set server.token="your-secret-token" \
  --set persistence.storageClassName="your-rwx-storageclass"

# Trigger job update DB ngay (không chờ 12h)
kubectl create job --from=cronjob/trivy-server-db-updater trivy-db-init
kubectl wait --for=condition=complete job/trivy-db-init --timeout=300s
```

## Dùng từ GitHub Actions runner

```bash
trivy image \
  --server http://<LoadBalancer-IP>:4954 \
  --token "your-secret-token" \
  --skip-db-update \
  myimage:tag
```

## Values quan trọng

| Key | Default | Mô tả |
|-----|---------|-------|
| `replicaCount` | `2` | Số pods. Set `1` nếu chưa có RWX storage |
| `server.token` | `change-me` | **Phải đổi** trước khi deploy |
| `persistence.storageClassName` | `seaweedfs-sc` | StorageClass RWX của bạn |
| `dbUpdater.schedule` | `0 */12 * * *` | Tần suất update DB |
| `podAntiAffinity.enabled` | `true` | Đẩy pods ra các nodes khác nhau |

## Lưu ý: single replica

Nếu set `replicaCount: 1`, CronJob sẽ **không** được tạo và pods sẽ **không** có `--skip-db-update` — DB tự update khi nhận scan request như bare-metal service.
