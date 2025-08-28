# Google Cloud Storage with Django Example Project

I took me a while to figure out how to set up Google Cloud Storage with Django
so that it works both locally during development and when deployed to a non
Google platform like Heroku.

The bucket, service account and credentials are set up using Terraform, but feel free
to do that manually on the Google Cloud Console or using `gcloud` CLI.

Documentation:

- [Django Storages](https://django-storages.readthedocs.io/en/latest/backends/gcloud.html)
- [Google Cloud Python library authentication](https://googleapis.dev/python/google-api-core/latest/auth.html)
- [Google Auth Library for Python User Guide](https://googleapis.dev/python/google-auth/latest/user-guide.html)

## Usage

1. Create a Google Cloud project.
1. Install [Terraform](https://learn.hashicorp.com/tutorials/terraform/install-cli)

Create and edit `terraform.tfvars`:

    cp terraform.tfvars.example terraform.tfvars

Set up bucket and service account:

    terraform init
    terraform apply

## Run locally

Add variables to `.env.local` from Terraform output:

    cp .env.local.example .env.local

Set up virtual environment and install dependencies:

    python -m venv .venv
    source .venv/bin/activate
    pip install -r requirements.txt

Test Google Cloud Storage integration:

    env $(cat .env.local | xargs) ./manage.py test

Should print `OK` if everything is set up correctly.

## Deploy to Heroku

1. Install [Heroku CLI](https://devcenter.heroku.com/articles/heroku-cli)

Add variables to `.env.remote` from Terraform output:

    cp .env.remote.example .env.remote

Set up app:

    heroku apps:create django-google-storage
    heroku config:set DISABLE_COLLECTSTATIC=1
    xargs heroku config:set < .env.remote

Deploy app:

    git push heroku main

Test Google Cloud Storage integration:

    heroku run ./manage.py test

Should print `OK` if everything is set up correctly.