# Copyright (c) 2021 Huawei Technologies Co., Ltd.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

PRO_NAME=sqlines

function usage()
{
    echo " "
    echo "BUILD AND REMOVE"
    echo " "
    echo "    install  :   sh build.sh -i"
    echo "    uninstall:   sh build.sh -m"
    echo " "
}

function install()
{
    cd sqlines
    make clean
    make
    mv $PRO_NAME ../bin
    make clean
    cd ..
    echo 'Install Sqlines successfully.'
}

function uninstall()
{
    if [ -f bin/$PRO_NAME ]; then
        cd sqlines
        make clean
        cd ..
        rm bin/$PRO_NAME
        echo 'Uninstall Sqlines successfully.'
    else
	echo 'ERROR: There is no Sqlines.'
    fi
}

if [ "$1" = "-i" ] ;then
        install
elif [ "$1" = "-m" ] ;then
        uninstall
else
        usage
fi

