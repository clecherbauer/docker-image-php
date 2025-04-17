FROM registry.gitlab.com/clecherbauer/docker-images/debian:bookworm

USER root

COPY .build /.build
RUN /.build/build.sh

ENV LANG de_CH.UTF-8
ENV LANGUAGE de_CH.UTF-8
ENV LC_ALL de_CH.UTF-8

EXPOSE 80
