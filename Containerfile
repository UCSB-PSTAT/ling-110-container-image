FROM registry.cloud.college.ucsb.edu/ucsb/jupyter-base:latest

MAINTAINER LSIT Systems <lsitops@lsit.ucsb.edu>

USER root

RUN apt update && \
    apt install -y \
        git \
        wget \
        tcsh \
        gawk \
        tar \
        jq \
        make && \
    apt-get clean

#-- Install SRILM
RUN mkdir /usr/bin/srilm
WORKDIR /usr/bin/srilm

COPY me_patch.diff .
RUN wget -q https://sjtodd.github.io/ling110/srilm-1.7.3.tar.gz && \
    tar xvf srilm-1.7.3.tar.gz && \
    # Fix SRILM path in top-level Makefile
    sed -i '1i SRILM = /usr/bin/srilm' Makefile && \
    # Inject -std=gnu89 into all Makefiles to ensure C compatibility on GCC 14+
    find . -name "Makefile*" -exec sed -i 's/CFLAGS +=/CFLAGS += -std=gnu89 /g' {} + && \
    # Apply template instantiation fix. Use -p0 because the diff paths are relative to the root.
    patch -p0 < me_patch.diff && \
    rm me_patch.diff && \
    make MAKE_PIC=yes World && \
    make cleanest && \
    #free 60 MB
    rm -rf /usr/bin/srilm/srilm-1.7.3.tar.gz

#-- Install GitHub CLI
RUN (type -p wget >/dev/null || (sudo apt update && sudo apt install wget -y)) \
	&& sudo mkdir -p -m 755 /etc/apt/keyrings \
	&& out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
	&& cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
	&& sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
	&& sudo mkdir -p -m 755 /etc/apt/sources.list.d \
	&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
	&& sudo apt update \
	&& sudo apt install gh -y

RUN mamba install -y gensim &&\
    mamba clean -afy &&\
    /usr/local/bin/fix-permissions "${CONDA_DIR}" || true

#-- Install additional packages
RUN pip install scikit-learn \
    pytest \
    PTable \
    nltk \
    arpa \
    morfessor \
    rich \
    click \
    nbstripout

#-- copy the course setup files
COPY dist/ /opt/ling110/
RUN chmod +x /opt/ling110/bin/*
RUN ln -s /opt/ling110/bin/ling110 /usr/local/bin/ling110
RUN bash /opt/ling110/bin/bootstrap_env.sh

# Set environment variables for SRILM
ENV LC_NUMERIC=C \
    PATH=$PATH:/usr/bin/srilm/bin:/usr/bin/srilm/bin/i686-m64

WORKDIR /home/jovyan

#systems housekeeping
RUN chown -R $NB_USER:users /home/jovyan/


USER $NB_USER

# install gh-student extension in user space
RUN gh extension install foundation50/gh-student
