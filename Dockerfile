# استفاده از ایمیج رسمی Keycloak
FROM keycloak/keycloak:26.3.3

# برای اکسترکت و اصلاح اسکریپت‌ها نیاز به دسترسی root داریم
USER root
WORKDIR /opt/keycloak

# بسته‌ی ساخته‌شده‌ی Keycloak که کنار همین Dockerfile قرار دارد
COPY keycloak-26.3.3.tar.gz /tmp/keycloak.tar.gz

# جایگزینی کامل محتویات /opt/keycloak با بسته‌ی شما
# + نصب dos2unix در صورت نیاز
# + اصلاح line ending اسکریپت‌ها
RUN set -eux; \
    rm -rf /opt/keycloak/*; \
    tar -xzf /tmp/keycloak.tar.gz -C /opt/keycloak --strip-components=1 --no-same-owner; \
    if ! command -v dos2unix >/dev/null 2>&1; then \
      microdnf install -y dos2unix && microdnf clean all; \
    fi; \
    find /opt/keycloak/bin -type f -name "*.sh" -exec dos2unix {} \; || true; \
    rm -f /tmp/keycloak.tar.gz

# کپی کردن تم سفارشی tavana-fa به داخل ایمیج
COPY themes/tavana-fa /opt/keycloak/themes/tavana-fa

# تنظیم مجوزها
RUN chmod +x /opt/keycloak/bin/*.sh; \
    chown -R 1000:0 /opt/keycloak

# Build / Optimize داخل ایمیج
RUN /opt/keycloak/bin/kc.sh build

# بازگشت به یوزر پیش‌فرض Keycloak
USER 1000
EXPOSE 8080

# اجرای Keycloak در حالت optimized
ENTRYPOINT ["/opt/keycloak/bin/kc.sh","start","--optimized"]
