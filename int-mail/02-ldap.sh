#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive
debconf-set-selections <<EOT
slapd slapd/password1 password Skills39!
slapd slapd/password2 password Skills39!
slapd slapd/domain string gresik.id
slapd shared/organization string Gresik
slapd slapd/no_configuration boolean false
slapd slapd/purge_database boolean true
slapd slapd/move_old_database boolean true
EOT
apt update && apt install -y slapd ldap-utils
dpkg-reconfigure -f noninteractive slapd
systemctl restart slapd
sleep 2

# overlay memberof: harus dipasang SEBELUM grup dibuat
if ! ldapsearch -Q -Y EXTERNAL -H ldapi:/// -b cn=config '(objectClass=olcMemberOf)' dn | grep -q '^dn:'; then
ldapmodify -Q -Y EXTERNAL -H ldapi:/// <<EOT
dn: cn=module{0},cn=config
changetype: modify
add: olcModuleLoad
olcModuleLoad: memberof
EOT
ldapadd -Q -Y EXTERNAL -H ldapi:/// <<EOT
dn: olcOverlay=memberof,olcDatabase={1}mdb,cn=config
objectClass: olcOverlayConfig
objectClass: olcMemberOf
olcOverlay: memberof
olcMemberOfGroupOC: groupOfNames
EOT
fi

HASH=$(slappasswd -s 'Skills39!')
# pasang password admin langsung, karena debconf tidak menyimpannya
ldapmodify -Q -Y EXTERNAL -H ldapi:/// <<EOT
dn: olcDatabase={1}mdb,cn=config
changetype: modify
replace: olcRootPW
olcRootPW: $HASH
EOT
ldapadd -x -D cn=admin,dc=gresik,dc=id -w 'Skills39!' <<EOT
dn: ou=users,dc=gresik,dc=id
objectClass: organizationalUnit
ou: users

dn: ou=groups,dc=gresik,dc=id
objectClass: organizationalUnit
ou: groups

dn: ou=services,dc=gresik,dc=id
objectClass: organizationalUnit
ou: services

dn: uid=boaz,ou=users,dc=gresik,dc=id
objectClass: inetOrgPerson
uid: boaz
cn: Boaz Salossa
sn: Salossa
mail: boaz.salossa@gresik.id
userPassword: $HASH

dn: uid=budi,ou=users,dc=gresik,dc=id
objectClass: inetOrgPerson
uid: budi
cn: Budi Sudarsono
sn: Sudarsono
mail: budi.sudarsono@gresik.id
userPassword: $HASH

dn: cn=mail,ou=groups,dc=gresik,dc=id
objectClass: groupOfNames
cn: mail
member: uid=boaz,ou=users,dc=gresik,dc=id
member: uid=budi,ou=users,dc=gresik,dc=id

dn: uid=svc-mail,ou=services,dc=gresik,dc=id
objectClass: organizationalRole
objectClass: uidObject
objectClass: simpleSecurityObject
cn: Mail Server
uid: svc-mail
userPassword: $HASH
EOT

ldapsearch -x -LLL -D uid=svc-mail,ou=services,dc=gresik,dc=id -w 'Skills39!' \
  -b ou=users,dc=gresik,dc=id '(memberOf=cn=mail,ou=groups,dc=gresik,dc=id)' uid mail
