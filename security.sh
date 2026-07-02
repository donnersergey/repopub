#!/bin/bash
resultPosition=80
message() {
        echo -n $1
        n=$(( $resultPosition - $(echo -n $1 | wc -m) ))
        printf "%${n}s"
}
messageOK() {
        echo -e " [ \033[32mOK\033[0m ]"
}
messageFAIL() {
        echo -e "[ \033[31mFAIL\033[0m ] "
}
message 'Настройка iptables INPUT'
{
	iptables -F INPUT 
	iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 
	iptables -A INPUT -i lo -j ACCEPT 
	iptables -A INPUT -p tcp -m tcp --dport 22 -m state --state NEW -m hashlimit --hashlimit 1/hour --hashlimit-burst 2 --hashlimit-mode srcip --hashlimit-name SSH --hashlimit-htable-expire 360000 -j ACCEPT 
	iptables -A INPUT -p tcp -m tcp --dport 22 --tcp-flags SYN,RST,ACK SYN -j DROP 
	iptables -A INPUT -j DROP 
	iptables-save 
} > /dev/null 2> ./$(basename "$0" .sh)_error.log 
#&>/dev/null
[ $? -eq 0 ] && messageOK || messageFAIL
#iptables -nvL INPUT --line-numbers'
#cat /proc/net/ipt_hashlimit/SSH
