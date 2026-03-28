FULLNAME = ibcmon-ceers-2112
CONFIGFILE = config.toml
NAMESPACE = milkyway-dev

logs:
	kubectl logs deployment/${FULLNAME} \
		--namespace=${NAMESPACE} \
		--tail 100 -f

get-config:
	kubectl get secret ${FULLNAME}-config \
		--namespace=${NAMESPACE} \
		-o go-template='{{ index .data "${CONFIGFILE}" }}' \
		| base64 --decode \
		> ${CONFIGFILE}

update-config: ${CONFIGFILE}
	make update-secret
	make restart

update-secret: ${CONFIGFILE}
	kubectl create secret generic ${FULLNAME}-config \
		--namespace=${NAMESPACE} \
		--from-file=${CONFIGFILE}=./${CONFIGFILE} \
		--dry-run=client -o yaml \
		| kubectl apply -f -

restart:
	kubectl rollout restart deployment/${FULLNAME} --namespace=${NAMESPACE}
