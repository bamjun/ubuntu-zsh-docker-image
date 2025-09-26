# Ubuntu 22.04 LTS 기반 이미지
FROM ubuntu:22.04

# 메타데이터 설정
LABEL maintainer="khy5116@naver.com"
LABEL description="Custom Ubuntu Docker Image"
LABEL version="1.0"

# 환경 변수 설정
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Seoul

# 패키지 업데이트 및 필수 도구 설치
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    vim \
    nano \
    git \
    htop \
    tree \
    unzip \
    zip \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    zsh \
    sudo \
    build-essential \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Python 3.12 설치 (deadsnakes PPA 사용)
RUN apt-get update && apt-get install -y \
    software-properties-common \
    && add-apt-repository ppa:deadsnakes/ppa \
    && apt-get update \
    && apt-get install -y \
    python3.12 \
    python3.12-venv \
    python3.12-dev \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Python 3.12를 기본 python3로 설정
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.12 1

# uv 설치 (Python 패키지 매니저) - root로 설치 후 ubuntu 사용자에게 권한 부여
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    cp /root/.local/bin/uv /usr/local/bin/ && \
    cp /root/.local/bin/uvx /usr/local/bin/ && \
    chmod +x /usr/local/bin/uv /usr/local/bin/uvx

# uv를 PATH에 추가
ENV PATH="/home/ubuntu/.local/bin:$PATH"

# 한국어 로케일 설정
RUN apt-get update && apt-get install -y locales && \
    locale-gen ko_KR.UTF-8 && \
    rm -rf /var/lib/apt/lists/*

ENV LANG=ko_KR.UTF-8
ENV LANGUAGE=ko_KR:ko
ENV LC_ALL=ko_KR.UTF-8

# 작업 디렉토리 설정
WORKDIR /app

# 사용자 생성 (보안을 위해 root 사용자 대신 일반 사용자 사용)
RUN useradd -m -s /bin/bash ubuntu && \
    usermod -aG sudo ubuntu && \
    echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# ubuntu 사용자로 oh-my-zsh 설치 (비대화형 모드)
RUN sudo -u ubuntu sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# oh-my-zsh 테마 설치 (powerlevel10k)
RUN sudo -u ubuntu git clone https://github.com/romkatv/powerlevel10k.git /home/ubuntu/.oh-my-zsh/custom/themes/powerlevel10k

# zsh 플러그인 설치 (존재하는 플러그인만)
RUN sudo -u ubuntu git clone https://github.com/zsh-users/zsh-autosuggestions /home/ubuntu/.oh-my-zsh/custom/plugins/zsh-autosuggestions
RUN sudo -u ubuntu git clone https://github.com/zsh-users/zsh-syntax-highlighting /home/ubuntu/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
RUN sudo -u ubuntu git clone https://github.com/zsh-users/zsh-completions /home/ubuntu/.oh-my-zsh/custom/plugins/zsh-completions
RUN sudo -u ubuntu git clone https://github.com/zsh-users/zsh-history-substring-search /home/ubuntu/.oh-my-zsh/custom/plugins/zsh-history-substring-search

# zsh 설정 파일 생성
RUN sudo -u ubuntu bash -c 'echo "ZSH_THEME=\"powerlevel10k/powerlevel10k\"" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "POWERLEVEL9K_MODE=\"nerdfont-complete\"" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(time dir vcs)" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status)" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "POWERLEVEL9K_TIME_FOREGROUND=\"black\"" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-completions zsh-history-substring-search)" >> /home/ubuntu/.zshrc' && \
    sudo -u ubuntu bash -c 'echo "export PATH=\"\$HOME/.local/bin:\$PATH\"" >> /home/ubuntu/.zshrc'

# 기본 셸을 zsh로 변경
RUN usermod -s /bin/zsh ubuntu

# install homebrew (using bash instead of sh)
RUN sudo -u ubuntu bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# add homebrew to path (using hardcoded path since brew command is not available yet)
RUN sudo -u ubuntu bash -c 'echo "eval \"\$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)\"" >> /home/ubuntu/.zshrc'

# 사용자 전환
USER ubuntu

# 기본 명령어 설정
CMD ["/bin/zsh"]
