FROM pandoc/typst:3.14.0@sha256:a4638042e306ab37439a44428383b687c9bc9f4f21fc68f8006e0d9bf9dc624a AS build_pdf
COPY ./src ./src
COPY ./typst ./typst
COPY ./typst_compile.sh ./typst_compile.sh
RUN ./typst_compile.sh

FROM peaceiris/mdbook:v0.5.0@sha256:f7bfc3c348b7b2f1f570092c2d2c0d32c58e02554f1b961e50a25af73cb7f942 AS build

WORKDIR /book

COPY --from=build_pdf /data/src/ ./src/
COPY ./theme ./theme
COPY ./book.toml ./

RUN mdbook build --dest-dir ./dest

FROM nginx:1.31-alpine@sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae
COPY --from=build /book/dest /usr/share/nginx/html
