#!/bin/bash

target=$1
mode=$2

nmap_tcp(){
    
    echo "nmap -sS --min-rate 2000 -p- -n -r -Pn ${target} -vv -oN ${target}_tcp.txt"
    nmap -sS --min-rate 2000 -p- -n -r -Pn ${target} -vv -oN ${target}_tcp.txt

}

nmap_udp(){
    
    echo "nmap -sU --min-rate 2000 -n -r -Pn ${target} -vv -oN ${target}_udp.txt"
    nmap -sU --min-rate 2000 -n -r -Pn ${target} -vv -oN ${target}_udp.txt

}


detail_scan(){

    ports=()
    count=0

    while read tcp_port;
    do

        if [[ ${tcp_port} =~ ^[0-9]+/[a-z] ]]; then

            ports[${count}]=`echo ${tcp_port} | awk '{print $1}' | awk -F '/' '{print $1}'`
            ((count++))
        fi

    done < "${target}_tcp.txt"


    while read udp_port;
    do

        if [[ ${udp_port} =~ ^[0-9]+/[a-z] ]]; then

            ports[${count}]=`echo ${udp_port} | awk '{print $1}' | awk -F '/' '{print $1}'`
            ((count++))
        fi

    done < "${target}_udp.txt"


    echo "nmap -sUVC -T4 -p ${ports[@]} -r -n -Pn ${target} -oN ${target}_version"
    nmap -sUVC -T4 -p ${ports[@]} -r -n -Pn ${target} -oN ${target}_version
}


if [ $# == 0 ]; then

    echo "./detail_scanner.sh <target> <mode>"

fi

if [ ${mode} = "tcp" ]; then

    nmap_tcp $1

elif [ ${mode} = "udp" ]; then
    
    nmap_udp $1

elif [ ${mode} = "both" ]; then

    nmap_tcp $1
    nmap_udp $1

fi

detail_scan $1

