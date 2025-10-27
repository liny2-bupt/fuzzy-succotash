#export HTTP_PROXY=http://127.0.0.1:7890
#export HTTPS_PROXY=http://127.0.0.1:7890

# docker build \
#--build-arg https_proxy=$HTTP_PROXY --build-arg http_proxy=$HTTP_PROXY \
#--build-arg HTTP_PROXY=$HTTP_PROXY --build-arg HTTPS_PROXY=$HTTP_PROXY \
# --network=host -t ultralytics_ros:latest -f Dockerfile .; 

docker build \
--network=host -t ultralytics_ros:latest -f Dockerfile .; 