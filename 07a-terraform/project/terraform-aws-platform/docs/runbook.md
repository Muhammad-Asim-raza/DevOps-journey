# Runbook
## Deploy: merge PR, approve the staging environment, check the apply log.
## Roll back: revert the commit; pipeline re-applies the previous config.
## ECS tasks unhealthy: check target group health reasons, SG from ALB SG,
   container port/path, log group /ecs/devops-journey-<env>.
## State lock stuck: confirm no run is active, then terraform force-unlock ID.
## Drift issue opened: decide revert (apply) or adopt (update code/import).
## Destroy lab: terraform destroy in live/staging, then verify with aws CLIs.
