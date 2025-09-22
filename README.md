[[_TOC_]]

# MongoDB Prometheus Exporter

## Repository Structure

* `.gitlab-ci.yml` - the CI/CD pipelines configuration.
* `./build.sh` - the entrypoint for build job, it starts docker image build.
* `./description.yaml` - descibes buld sructure of MongoDB Prometheus Exporter docker image.
* `./Dockerfile` - the Dockerfile for MongoDB Prometheus Exporter docker image.
* `./run.sh` - the entrypoint of Docker image.

## Evergreen Strategy

To keep the component up to date, the following activities should be performed regularly:

* Vulnerabilities fixing.
* Bug-fixing, improvement and feature implementation.
