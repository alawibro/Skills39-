#!/bin/bash
# Jalankan setelah 01-dns, 02-ldap, 03-ca
set -e
cd "$(dirname "$0")"
export DEBIAN_FRONTEND=noninteractive
debconf-set-selections <<EOT
postfix postfix/main_mailer_type select Internet Site
postfix postfix/mailname string gresik.id
roundcube-core roundcube/dbconfig-install boolean true
roundcube-core roundcube/database-type select sqlite3
EOT
apt update
apt install -y postfix postfix-ldap dovecot-imapd dovecot-ldap \
  apache2 php libapache2-mod-php roundcube roundcube-sqlite3 roundcube-plugins php-ldap php-net-ldap3

getent group vmail >/dev/null || groupadd -g 5000 vmail
id vmail >/dev/null 2>&1 || useradd -u 5000 -g 5000 -d /var/vmail -s /usr/sbin/nologin vmail
install -d -o vmail -g vmail -m 750 /var/vmail

install -d -m 755 /etc/ssl/gresik
install -m 644 /opt/grading/ca/mail.pem         /etc/ssl/gresik/mail.pem
install -m 600 /opt/grading/ca/private/mail.key /etc/ssl/gresik/mail.key

# --- Postfix
install -m 640 -g postfix ldap-mailbox.cf /etc/postfix/ldap-mailbox.cf
postconf -e "myhostname=int-mail.gresik.id" "mydomain=gresik.id" "myorigin=\$mydomain" \
  "mydestination=localhost" "inet_interfaces=all" "inet_protocols=ipv4" \
  "virtual_mailbox_domains=gresik.id" \
  "virtual_mailbox_maps=ldap:/etc/postfix/ldap-mailbox.cf" \
  "virtual_mailbox_base=/var/vmail" "virtual_minimum_uid=5000" \
  "virtual_uid_maps=static:5000" "virtual_gid_maps=static:5000" \
  "smtpd_tls_cert_file=/etc/ssl/gresik/mail.pem" \
  "smtpd_tls_key_file=/etc/ssl/gresik/mail.key" \
  "smtpd_tls_security_level=may" \
  "smtpd_sasl_type=dovecot" "smtpd_sasl_path=private/auth"
postconf -M "submission/inet=submission inet n - y - - smtpd"
postconf -P "submission/inet/smtpd_tls_security_level=encrypt" \
  "submission/inet/smtpd_sasl_auth_enable=yes" \
  "submission/inet/smtpd_relay_restrictions=permit_sasl_authenticated,reject"

# --- Dovecot
cp -n /etc/dovecot/dovecot.conf /etc/dovecot/dovecot.conf.bak || true
cp dovecot.conf /etc/dovecot/dovecot.conf
chmod 640 /etc/dovecot/dovecot.conf
doveconf -n >/dev/null

# --- Roundcube
CONF=/etc/roundcube/config.inc.php
sed -i '/# LKS-MULAI/,/# LKS-SELESAI/d' $CONF
cat >> $CONF <<'EOT'
# LKS-MULAI
$config['imap_host'] = 'ssl://int-mail.gresik.id:993';
$config['smtp_host'] = 'tls://int-mail.gresik.id:587';
$config['smtp_user'] = '%u';
$config['smtp_pass'] = '%p';
$config['mail_domain'] = 'gresik.id';
# alamat email pengguna diambil dari atribut mail di LDAP
$config['plugins'][] = 'new_user_identity';
$config['new_user_identity_addressbook'] = 'gresik';
$config['new_user_identity_match'] = 'uid';
$config['ldap_public']['gresik'] = [
    'name' => 'Gresik', 'hosts' => ['127.0.0.1'], 'port' => 389, 'ldap_version' => 3,
    'bind_dn' => 'uid=svc-mail,ou=services,dc=gresik,dc=id', 'bind_pass' => 'Skills39!',
    'base_dn' => 'ou=users,dc=gresik,dc=id', 'scope' => 'sub',
    'filter' => '(objectClass=inetOrgPerson)', 'search_fields' => ['uid', 'mail'],
    'fieldmap' => ['name' => 'cn', 'email' => 'mail', 'uid' => 'uid'],
];
# LKS-SELESAI
EOT
DOCROOT=/var/lib/roundcube/public_html
[ -d $DOCROOT ] || DOCROOT=/var/lib/roundcube
sed "s#__DOCROOT__#$DOCROOT#" roundcube.conf > /etc/apache2/sites-available/webmail.conf
a2enmod ssl
a2enconf roundcube
a2dissite 000-default
a2ensite webmail
apache2ctl configtest

systemctl enable postfix dovecot apache2
systemctl restart dovecot postfix apache2
ss -lntp | grep -E ':(25|443|587|993)\b'
