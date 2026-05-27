FROM nikolaik/python-nodejs:python3.11-nodejs20
    
# Install GitHub CLI and Atlassian CLI from signed apt repositories
RUN set -eux; \
    apt-get update; \
    apt-get install -y gh curl gnupg; \
    mkdir -p -m 755 /etc/apt/keyrings; \
    curl -fsSL https://acli.atlassian.com/gpg/public-key.asc | gpg --dearmor -o /etc/apt/keyrings/acli-archive-keyring.gpg; \
    chmod go+r /etc/apt/keyrings/acli-archive-keyring.gpg; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/acli-archive-keyring.gpg] https://acli.atlassian.com/linux/deb stable main" > /etc/apt/sources.list.d/acli.list; \
    apt-get update; \
    apt-get install -y acli; \
    acli --version; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*

# Create config directories for persistent credential storage
RUN mkdir -p /root/shared/.config/gh && \
    mkdir -p /root/shared/.atlassian && \
    mkdir -p /root/.config/gh && \
    mkdir -p /root/.atlassian

# Symlink CLI config to persistent volume so credentials persist across container restarts
RUN ln -sf /root/shared/.config/gh /root/.config/gh && \
    ln -sf /root/shared/.atlassian /root/.atlassian

# Install Playwright and browsers
RUN pip install playwright && \
    playwright install chromium --with-deps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
