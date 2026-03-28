FULLNAME = way-apis-dev
CONFIGFILE = config.yaml
NAMESPACE = way-dev

CRONJOB_A := way-apis-dev-deploy-user-vault
CRONJOB_B := way-apis-dev-create-interlace-cardholder


# ========== Helper Scripts ==========
restart:
	kubectl rollout restart deployment/${FULLNAME} --namespace=${NAMESPACE}

update-secret: ${CONFIGFILE}
	kubectl create secret generic ${FULLNAME}-config \
		--namespace=${NAMESPACE} \
		--from-file=${CONFIGFILE}=./${CONFIGFILE} \
		--dry-run=client -o yaml \
		| kubectl apply -f -

define get_latest_pod
	latest_job=$$(kubectl get jobs -n $(NAMESPACE) \
		-o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.metadata.ownerReferences[0].name}{"\n"}{end}' \
		| grep -w $(1) | sort | tail -n 1 | cut -f1); \
	if [ -z "$$latest_job" ]; then \
		echo "No job found for CronJob $(1)" >&2; exit 1; \
	fi; \
	latest_pod=$$(kubectl get pods -n $(NAMESPACE) -l job-name=$$latest_job \
		-o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | head -n 1); \
	if [ -z "$$latest_pod" ]; then \
		echo "No pod found for Job $$latest_job" >&2; exit 1; \
	fi; \
	echo $$latest_pod
endef


# ========== General Operations ==========

logs:
	@echo "=== Fetching logs for ${FULLNAME} ==="
	kubectl logs deployment/${FULLNAME} \
		--namespace=${NAMESPACE} \
		--tail 100 -f


# ========== Configuration Management ==========

get-config:
	@echo "=== Fetching config for ${FULLNAME}-config secret ==="
	kubectl get secret ${FULLNAME}-config \
		--namespace=${NAMESPACE} \
		-o go-template='{{ index .data "${CONFIGFILE}" }}' \
		| base64 --decode \
		> ${CONFIGFILE}

update-config: ${CONFIGFILE}
	@echo "=== Updating config for ${FULLNAME}-config secret ==="
	make update-secret
	make restart

get-service-account-key:
	@echo "=== Fetching config for ${FULLNAME}-service-account-key secret ==="
	kubectl get secret ${FULLNAME}-service-account-key \
		--namespace=${NAMESPACE} \
		-o go-template='{{ index .data "service-account-key.json" }}' \
		| base64 --decode \
		> service-account-key.json

update-service-account-key: service-account-key.json
	@echo "=== Updating config for ${FULLNAME}-service-account-key secret ==="
	kubectl create secret generic ${FULLNAME}-service-account-key \
		--namespace=${NAMESPACE} \
		--from-file=service-account-key.json=./service-account-key.json \
		--dry-run=client -o yaml \
		| kubectl apply -f -
	make restart

get-env:
	@echo "=== Fetching config for ${FULLNAME}-env secret ==="
	kubectl get secret ${FULLNAME}-env \
		-n ${NAMESPACE} \
		-o go-template='{{range $$k,$$v := .data}}{{printf "%s=%s\n" $$k (base64decode $$v)}}{{end}}' \
		> way-apis.env

update-env: way-apis.env
	@echo "=== Updating config for ${FULLNAME}-env secret ==="
	kubectl create secret generic ${FULLNAME}-env \
		--namespace=${NAMESPACE} \
		--from-env-file=./way-apis.env \
		--dry-run=client -o yaml \
		| kubectl apply -f -
	make restart


# ========== CronJobs Management ==========

cronjobs-status:
	@echo "=== CronJobs ==="
	kubectl get cronjobs -n $(NAMESPACE)
	@echo ""
	@echo "=== Recent Executed ==="
	kubectl get jobs -n $(NAMESPACE) --sort-by=.metadata.creationTimestamp | tail -n 10
	@echo ""

logs-deploy-user-vault:
	@echo "=== Fetching logs for $(CRONJOB_A) cronjob ==="
	@POD=$$($(call get_latest_pod,$(CRONJOB_A))); \
	kubectl logs -f -n $(NAMESPACE) $$POD

logs-create-interlace-cardholder:
	@echo "=== Fetching logs for $(CRONJOB_B) cronjob ==="
	@POD=$$($(call get_latest_pod,$(CRONJOB_B))); \
	kubectl logs -f -n $(NAMESPACE) $$POD
