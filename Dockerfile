# syntax=docker/dockerfile:1
FROM rust:1-slim-bookworm AS builder
WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/app/target \
    cargo build --release --locked \
 && cp target/release/aws /aws

# 셸과 패키지 관리자가 없는 실행 이미지. 비밀값은 이미지에 넣지 않는다.
FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=builder /aws /usr/local/bin/aws
# 쿠버네티스 runAsNonRoot가 확인할 수 있도록 숫자 UID로 지정
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/aws"]
