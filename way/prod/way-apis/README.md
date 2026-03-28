# Way APIs

The REST APIs for WAY services, providing endpoints for user management, card operations, KYC verification, and wallet integration.

## Application Maintenance Guide

### ⚙️ General Operations

#### View Application Logs

View last 100 lines of logs from the application:

```bash
$ make logs
```

---

### 🧩 Configuration Management

> ⚠️ **Important:** Never commit or upload configuration files to the GitHub repository.  
> Configuration files contain sensitive credentials and must be handled locally.

#### Retrieve Configuration Files

Retrieve current configurations from Kubernetes Secrets:

```bash
# Retrieve application config file
$ make get-config

# Retrieve service account key
$ make get-service-account-key

# Retrieve environment variables
$ make get-env
```

These commands will create or overwrite the following local files:
- `config.yaml` — Main configuration file.
- `service-account-key.json` — Service account key file.
- `way-apis.env` — Environment variables file.

---

#### Update Configurations


1. Retrieve the configuration file you want to update by following the instructions in [Retrieve Configuration Files](#retrieve-configuration-files).

2. Modify the configuration file as needed.

3. Apply the changes by uploading the updated configuration file and restarting the application with the commands below:

```bash
# Update main config and restart
$ make update-config

# Update service account key and restart
$ make update-service-account-key

# Update environment variables and restart
$ make update-env
```

---

### ⏰ CronJob Management

#### Check CronJob and Job Status

View all CronJobs and their most recently executed Jobs:

```bash
$ make cronjobs-status
```

Output example:

```
=== CronJobs ===
NAME                           SCHEDULE    SUSPEND   ACTIVE   LAST SCHEDULE   AGE
deploy-user-vault          0 * * * *   False     0        45m             2d

=== Recent Executed ===
NAME                                  COMPLETIONS   DURATION   AGE
deploy-user-vault-2938712         1/1           5s         43m
```

---

#### View Logs of the Latest CronJob Run

Each CronJob target has a shortcut for fetching the logs of the most recent run.

```bash
# For the 'deploy-user-vault' CronJob
$ make logs-deploy-user-vault

# For the 'create-interlace-cardholder' CronJob
$ make logs-create-interlace-cardholder
```
