FROM nginx:1.27.5-alpine3.21-slim

ARG BUILD_SHA=development

RUN addgroup -S appgroup \
    && adduser -S -D -H -G appgroup appuser \
    && chown -R appuser:appgroup /usr/share/nginx/html \
    && chown -R appuser:appgroup /var/cache/nginx \
    && chown -R appuser:appgroup /var/log/nginx \
    && touch /var/run/nginx.pid \
    && chown appuser:appgroup /var/run/nginx.pid

COPY app/index.html /usr/share/nginx/html/index.html
COPY app/nginx.conf /etc/nginx/conf.d/default.conf

RUN sed -i "s/BUILD_SHA_PLACEHOLDER/${BUILD_SHA}/g" \
    /usr/share/nginx/html/index.html

USER 100:102

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD ["wget", "-q", "-O", "/dev/null", "http://127.0.0.1:8080/healthz"]


CMD ["nginx", "-g", "daemon off;"]
