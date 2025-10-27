FROM ultralytics/ultralytics:8.2.62-jetson-jetpack5

# setup timezone
RUN echo 'Etc/UTC' > /etc/timezone && \
    apt-get update && \
    apt-get install -q -y --no-install-recommends tzdata && \
    rm -rf /var/lib/apt/lists/*

# install packages
RUN apt-get update && apt-get install -q -y --no-install-recommends \
    dirmngr \
    gnupg2 \
    && rm -rf /var/lib/apt/lists/*

# setup keys
RUN set -eux; \
    key='C1CF6E31E6BADE8868B172B4F42ED6FBAB17C654'; \
    export GNUPGHOME="$(mktemp -d)"; \
    gpg --batch --keyserver keyserver.ubuntu.com --recv-keys "$key"; \
    mkdir -p /usr/share/keyrings; \
    gpg --batch --export "$key" > /usr/share/keyrings/ros1-latest-archive-keyring.gpg; \
    gpgconf --kill all; \
    rm -rf "$GNUPGHOME"

# setup sources.list
RUN echo "deb [ signed-by=/usr/share/keyrings/ros1-latest-archive-keyring.gpg ] http://mirrors.ustc.edu.cn/ros/ubuntu/ focal main" > /etc/apt/sources.list.d/ros1-latest.list

# setup environment
ENV LANG C.UTF-8
ENV LC_ALL C.UTF-8

ENV ROS_DISTRO noetic

# install ros packages
RUN apt-get update && apt-get install -o Acquire::Retries=10 -y --no-install-recommends \
    ros-noetic-ros-core=1.5.0-1*  build-essential\
    && rm -rf /var/lib/apt/lists/*

# setup entrypoint
COPY ./ros_entrypoint.sh /

RUN chmod +x /ros_entrypoint.sh


RUN pip3  --no-cache-dir install rosnumpy


ENV DETECT_WS /usr/src/detect_ws
COPY detect_ws  $DETECT_WS

WORKDIR $DETECT_WS/src

RUN /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin_init_workspace"

WORKDIR $DETECT_WS/

RUN /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin_make"

# Remove exported models
RUN rm -rf tmp


ENTRYPOINT ["/ros_entrypoint.sh"]
CMD ["bash"]
