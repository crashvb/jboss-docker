FROM crashvb/supervisord:202612232218@sha256:d8f812a2b7e3ff7aa1d7f61448f70da3e92eb20564fc0bcc5169805397f26600
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:d8f812a2b7e3ff7aa1d7f61448f70da3e92eb20564fc0bcc5169805397f26600" \
	org.opencontainers.image.base.name="crashvb/supervisord:202612232218" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing jboss." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/jboss-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/jboss" \
	org.opencontainers.image.url="https://github.com/crashvb/jboss-docker"

# Install packages, download files ...
ENV JBOSS_HOME=/usr/share/jboss
ARG JBOSS_MANIFEST=1.9.1.GA-redhat-00002
ARG INSTALLER_VERSION=1.3.15.Final-redhat-00002
ARG INSTALLER_SHA256=b9f2c5838b2d3bb6ee50cf52d6aa8e42cf22cad986576b46ce59acc80e1cdb5a
# hadolint ignore=DL4006
RUN mkdir --parents /usr/share/man/man1 && \
	docker-apt openjdk-21-jdk-headless procps && \
	wget --quiet --output-document=/tmp/installer.jar \
		"https://maven.repository.redhat.com/ga/org/wildfly/prospero/prospero-cli/${INSTALLER_VERSION}/prospero-cli-${INSTALLER_VERSION}-shaded.jar" && \
	echo "${INSTALLER_SHA256}  /tmp/installer.jar" | sha256sum --check --strict && \
	java -jar /tmp/installer.jar install --profile=eap-8.1 \
		--manifest="org.jboss.eap.channels:eap-8.1:${JBOSS_MANIFEST}" \
		--repositories=https://maven.repository.redhat.com/ga/ \
		--dir="${JBOSS_HOME}" --accept-license-agreements && \
	rm --force /tmp/installer.jar

# Configure: jboss
RUN useradd --comment="JBoss Daemon" --home=${JBOSS_HOME} --shell=/bin/bash jboss && \
	chown --recursive jboss:jboss ${JBOSS_HOME}

# Configure: profile
RUN echo "export JBOSS_HOME=${JBOSS_HOME}" > /etc/profile.d/jboss.sh && \
	chmod 0755 /etc/profile.d/jboss.sh

# Configure: supervisor
COPY supervisord.jboss.conf /etc/supervisor/conf.d/jboss.conf

# Configure: entrypoint
COPY entrypoint.jboss /etc/entrypoint.d/jboss

# Configure: healthcheck
COPY healthcheck.jboss /etc/healthcheck.d/jboss

EXPOSE 8080/tcp
