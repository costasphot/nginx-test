# Dockerfile

FROM nginx:latest
LABEL org.opencontainers.image.authors="Costas Phot <sdt2200234@uoa.gr>"

# - Copy our 'index.html' to the internal path inside the nginx container image, to set it as the default homepage at '/'
# - '/usr/share/nginx/html/' is the document root, which will be served automatically
COPY index.html /usr/share/nginx/html/index.html

# Overwrite the default server config (not adding my own config to avoid conflicts)
COPY default.conf /etc/nginx/conf.d/default.conf
