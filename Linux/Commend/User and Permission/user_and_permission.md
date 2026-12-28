
User Doc:
=========

Linux Users and Groups: Standard Reference
1. Core concepts
User: an identity that owns files and runs processes. Each user has a UID.
Group: a collection of users, used to share access. Each group has a GID.
Primary group: the group a user's new files get by default. Every user has exactly one, stored in /etc/passwd.
Secondary (supplementary) groups: extra groups a user belongs to, stored in /etc/group.
root: UID 0, with unrestricted access.
UID/GID ranges
Range	Type
0	root
1-999	System/service accounts (e.g. www-data, sshd)
1000-59999	Regular users
65534	nobody

The exact ranges are defined in /etc/login.defs (UID_MIN, UID_MAX, SYS_UID_MIN, etc.).

2. Account database files
File	Purpose	Permissions
/etc/passwd	User accounts	644
/etc/shadow	Password hashes and aging info	640
/etc/group	Groups and members	644
/etc/gshadow	Group passwords and admins	640
/etc/login.defs	Defaults (UID ranges, password aging)	644
/etc/skel/	Template files copied into new home directories	
/etc/passwd format
username:x:UID:GID:comment:home:shell
sohel:x:1000:1000:Sohel Rana:/home/sohel:/bin/bash

The x means the password hash is stored in /etc/shadow.

/etc/shadow format
username:hash:lastchange:min:max:warn:inactive:expire:reserved

A hash starting with ! or * means the password is locked or login by password is disabled.

/etc/group format
groupname:x:GID:member1,member2

Only secondary members are listed here. Users whose primary group is this group do not appear in the member list.

3. Listing users
All users
bash
getent passwd                      # all users (includes LDAP/SSSD, preferred)
cat /etc/passwd                    # local users only
cut -d: -f1 /etc/passwd            # usernames only
compgen -u                         # usernames only (bash builtin)
Regular (human) users only
bash
awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd
getent passwd {1000..60000}        # alternative
System users only
bash
awk -F: '$3 < 1000 {print $1}' /etc/passwd
Users who can log in (have a real shell)
bash
grep -vE 'nologin|false' /etc/passwd
One specific user
bash
id sohel                           # UID, GID, all groups
id -u sohel                        # UID only
id -gn sohel                       # primary group name
id -Gn sohel                       # all group names
getent passwd sohel                # full passwd entry
grep '^sohel:' /etc/passwd         # same, local file only
groups sohel                       # groups of the user
passwd -S sohel                    # password status (needs sudo)
sudo chage -l sohel                # password aging details
lastlog -u sohel                   # last login time
last sohel                         # login history

Check whether a user exists:

bash
id sohel &>/dev/null && echo "exists" || echo "not found"
Currently logged-in users
bash
who                                # who is logged in
w                                  # who and what they are running
users                              # names only
whoami                             # your own username
4. Listing groups
All groups
bash
getent group                       # all groups (preferred)
cat /etc/group                     # local groups only
cut -d: -f1 /etc/group             # group names only
compgen -g                         # group names (bash builtin)
One specific group
bash
getent group sudo                  # name, GID, members
getent group sudo | cut -d: -f4    # members only
getent group 1000                  # lookup by GID
Groups of a user
bash
groups                             # groups of the current user
groups sohel                       # groups of a given user
id -Gn sohel                       # same, via id
Members of a group
bash
getent group groupname | cut -d: -f4        # secondary members
awk -F: '$4 == 1000 {print $1}' /etc/passwd # users with GID 1000 as primary group
sudo apt install members && members groupname   # lists all members (Debian/Ubuntu)
Check whether a group exists
bash
getent group groupname >/dev/null && echo "exists" || echo "not found"
5. Creating users
adduser (Debian/Ubuntu, friendly, interactive)
bash
sudo adduser alice
sudo adduser --disabled-password --gecos "" alice    # no password prompt
sudo adduser --system --group --no-create-home svc   # system user
useradd (low-level, available on all distros)
bash
sudo useradd -m -s /bin/bash alice
sudo passwd alice

Common options:

Option	Meaning
-m	Create the home directory
-d /path	Set the home directory
-s /bin/bash	Set the login shell
-g group	Set the primary group
-G g1,g2	Set secondary groups
-u 1500	Set a specific UID
-c "Full Name"	Comment (GECOS) field
-e 2026-12-31	Account expiry date
-r	Create a system account

Note that useradd without -m does not create a home directory on most distros, and it sets no password until you run passwd.

6. Modifying users
bash
sudo usermod -aG groupname alice       # add to a secondary group (keep -a!)
sudo usermod -G g1,g2 alice            # REPLACES all secondary groups
sudo usermod -g newprimary alice       # change primary group
sudo usermod -s /bin/zsh alice         # change shell
sudo usermod -d /new/home -m alice     # change home and move its contents
sudo usermod -l newname alice          # rename login (home dir is not renamed)
sudo usermod -c "New Comment" alice    # change comment
sudo usermod -u 2000 alice             # change UID (files in home may need chown)
sudo usermod -e 2026-12-31 alice       # set expiry date
sudo usermod -L alice                  # lock account
sudo usermod -U alice                  # unlock account
sudo passwd alice                      # set/change password
sudo passwd -l alice                   # lock password
sudo passwd -u alice                   # unlock password
sudo passwd -e alice                   # force password change at next login
7. Deleting users
bash
sudo userdel alice                     # delete user, keep home directory
sudo userdel -r alice                  # delete user and home directory
sudo deluser --remove-home alice       # Debian/Ubuntu equivalent

A user cannot be deleted while logged in or running processes. Check with ps -u alice and stop them with sudo pkill -u alice.

8. Group management
bash
sudo groupadd developers               # create group
sudo groupadd -g 2000 developers       # create with a specific GID
sudo groupadd -r svcgroup              # system group
sudo groupmod -n newname developers    # rename group
sudo groupmod -g 2500 developers       # change GID
sudo groupdel developers               # delete group

Membership:

bash
sudo usermod -aG developers alice      # add a user
sudo gpasswd -a alice developers       # add a user (alternative)
sudo gpasswd -d alice developers       # remove a user
sudo gpasswd -M alice,bob developers   # set the full member list
sudo gpasswd -A alice developers       # make alice a group administrator
sudo deluser alice developers          # Debian/Ubuntu remove

A group cannot be deleted while it is the primary group of any user.

Membership changes apply only to new login sessions. To apply them in the current shell:

bash
newgrp developers                      # starts a shell with this group active
9. Password policy and aging
bash
sudo chage -l alice                    # show aging info
sudo chage -M 90 alice                 # maximum password age: 90 days
sudo chage -m 7 alice                  # minimum days between changes
sudo chage -W 14 alice                 # warn 14 days before expiry
sudo chage -E 2026-12-31 alice         # account expiry date
sudo chage -d 0 alice                  # force change at next login

System-wide defaults are in /etc/login.defs (PASS_MAX_DAYS, PASS_MIN_DAYS, PASS_WARN_AGE).

10. Switching users and privilege
bash
su - alice                             # switch user (needs alice's password)
sudo -u alice command                  # run one command as alice
sudo -i                                # root login shell
sudo -l                                # list what you may run with sudo

Admin group names differ by distro:

Debian/Ubuntu: sudo
RHEL/CentOS/Fedora: wheel

Edit sudo rules only with sudo visudo (or visudo -f /etc/sudoers.d/name).

11. File ownership and permissions (basics)
bash
ls -l file                             # shows owner, group, permissions
chown alice file                       # change owner
chown alice:developers file            # change owner and group
chgrp developers file                  # change group only
chmod 644 file                         # set permissions numerically
chmod u+x,g-w,o-rwx file               # symbolic form
Digit	Permission
4	read (r)
2	write (w)
1	execute (x), or enter a directory

Digits are given in the order owner, group, others, so 640 means owner rw-, group r--, others none.

12. Quick cheat sheet
Task	Command
List all users	getent passwd
List usernames only	cut -d: -f1 /etc/passwd
List regular users	awk -F: '$3>=1000 && $3<65534{print $1}' /etc/passwd
Show one user	id username
List all groups	getent group
Show one group	getent group groupname
Groups of a user	groups username
Members of a group	getent group groupname | cut -d: -f4
Who is logged in	who or w
Last logins	last / lastlog
Create user	sudo adduser name
Delete user	sudo userdel -r name
Create group	sudo groupadd name
Add user to group	sudo usermod -aG group user
Remove user from group	sudo gpasswd -d user group
Lock / unlock user	sudo usermod -L user / -U user

I can put this into a Word file, PDF, or editable doc if you'd like to keep it as a document.




Permission Doc:
===============

Linux File Permissions: Standard Reference
1. Core concepts

Every file and directory has:

An owner (a user)
A group
Three permission sets: user (u), group (g), others (o). a means all three.

Access is checked in this order, and the first match wins:

If you are the owner, the owner permissions apply.
Otherwise, if you are in the file's group, the group permissions apply.
Otherwise, the others permissions apply.

root bypasses these checks (with some exceptions, such as read-only mounts and immutable files).

2. Reading permissions
$ ls -l
-rwxr-xr--  1 sohel developers 4096 Nov 29 10:00 script.sh
drwxr-x---  2 sohel developers 4096 Nov 29 10:00 project
lrwxrwxrwx  1 sohel sohel        11 Nov 29 10:00 link -> script.sh

Breakdown of -rwxr-xr--:

Position	Meaning
1	File type
2-4	Owner permissions (rwx)
5-7	Group permissions (r-x)
8-10	Others permissions (r--)
File type characters
Char	Type
-	Regular file
d	Directory
l	Symbolic link
c	Character device
b	Block device
s	Socket
p	Named pipe (FIFO)
3. What r, w, x mean
Permission	On a file	On a directory
r (read)	View contents	List names (ls)
w (write)	Modify contents	Create, delete, rename entries (needs x too)
x (execute)	Run as a program	Enter it (cd) and access items inside by name

Important details:

Deleting a file depends on write permission on the directory, not on the file itself.
Without x on a directory, you cannot access anything inside it, even if you have r on the files.
Without r on a directory (but with x), you can open a file if you know its exact name, but cannot list the directory.
To reach a file, you need x on every parent directory in the path.
4. Numeric (octal) mode
Permission	Value
r	4
w	2
x	1
none	0

Add the values per class:

Symbolic	Calculation	Octal
rwx	4+2+1	7
rw-	4+2	6
r-x	4+1	5
r--	4	4
-wx	2+1	3
-w-	2	2
--x	1	1
---	0	0

So 755 = owner rwx, group r-x, others r-x.

Common modes
Mode	Symbolic	Typical use
777	rwxrwxrwx	Everyone full access (avoid)
755	rwxr-xr-x	Directories, executables
750	rwxr-x---	Directories private to owner and group
700	rwx------	Private directory (e.g. ~/.ssh)
664	rw-rw-r--	Files shared with a group
644	rw-r--r--	Regular files
640	rw-r-----	Files readable by the group only
600	rw-------	Private files (e.g. SSH private keys)
400	r--------	Read-only for the owner
5. Changing permissions with chmod
Numeric form
bash
chmod 644 file
chmod 755 dir
chmod -R 750 dir          # recursive
Symbolic form

Syntax: chmod [who][operator][permissions] file

Part	Values
who	u (owner), g (group), o (others), a (all)
operator	+ add, - remove, = set exactly
permissions	r, w, x, X, s, t
bash
chmod u+x script.sh            # add execute for owner
chmod g-w file                 # remove write from group
chmod o-rwx file               # remove all access for others
chmod a+r file                 # everyone can read
chmod u=rw,g=r,o= file         # set exactly: rw-r-----
chmod g=u file                 # copy owner permissions to group
chmod -R u+rwX,g+rX,o-rwx dir  # recursive

Capital X adds execute only to directories and to files that already have execute for someone. It is the safest way to fix permissions recursively.

Useful options
Option	Meaning
-R	Recursive
-v	Show each change
-c	Show only changes
--reference=file	Copy mode from another file
Setting files and directories separately
bash
find dir -type d -exec chmod 755 {} +
find dir -type f -exec chmod 644 {} +
6. Changing ownership
bash
chown alice file                  # change owner
chown alice:developers file       # change owner and group
chown :developers file            # change group only
chown -R alice:developers dir     # recursive
chgrp developers file             # change group only
chown --reference=ref file        # copy ownership from another file

Only root can change a file's owner. A regular user can change a file's group only to a group they belong to.

7. Special permission bits

A fourth leading digit in octal mode sets these.

Bit	Octal	On files	On directories
setuid	4000	Runs with the file owner's privileges	Ignored
setgid	2000	Runs with the file group's privileges	New items inherit the directory's group
sticky	1000	Ignored	Only the item's owner (or the directory owner or root) can delete or rename items
Display
Bit	Shown as	Meaning
setuid	s in owner execute slot	s = with execute, S = without
setgid	s in group execute slot	s = with execute, S = without
sticky	t in others execute slot	t = with execute, T = without
-rwsr-xr-x   /usr/bin/passwd      (setuid)
drwxrwsr-x   shared/              (setgid)
drwxrwxrwt   /tmp                 (sticky)
Setting
bash
chmod 4755 file         # setuid
chmod u+s file
chmod 2775 dir          # setgid
chmod g+s dir
chmod 1777 dir          # sticky
chmod +t dir
chmod u-s,g-s,-t file   # remove
Finding them
bash
find / -perm -4000 -type f 2>/dev/null     # setuid files
find / -perm -2000 -type f 2>/dev/null     # setgid files
find / -perm -1000 -type d 2>/dev/null     # sticky directories

Setuid files, especially root-owned ones, are a security risk, so audit them periodically. Setuid is ignored on shell scripts by most systems.

8. Default permissions and umask

New files and directories start from a base mode, and the umask removes bits from it.

Item	Base mode
New file	666
New directory	777

Result = base with the umask bits removed.

umask	New file	New directory
022	644	755
002	664	775
027	640	750
077	600	700
bash
umask             # show current umask (octal)
umask -S          # show symbolic form
umask 027         # set for the current shell

New files never get execute automatically, because the base for files is 666, not 777.

To make a umask permanent, set it in ~/.bashrc or ~/.profile for one user, or in /etc/login.defs (UMASK) or /etc/profile system-wide. Services use their own setting (for example UMask= in a systemd unit).

9. Access Control Lists (ACLs)

Standard permissions allow one owner and one group. ACLs allow permissions for additional specific users and groups.

bash
sudo apt install acl                      # Debian/Ubuntu, if not present

getfacl file                              # show ACL
setfacl -m u:alice:rw file                # give user alice rw
setfacl -m g:developers:rx dir            # give a group r-x
setfacl -R -m u:alice:rwX dir             # recursive
setfacl -d -m u:alice:rwX dir             # default ACL for new items in dir
setfacl -x u:alice file                   # remove one entry
setfacl -b file                           # remove all ACL entries

A + at the end of the mode in ls -l (for example -rw-rw-r--+) means the file has an ACL. When an ACL exists, the group bits in ls -l show the ACL mask, which limits the effective permissions of named users and groups.

The filesystem must support ACLs. This is the default on ext4 and XFS on modern distributions.

10. File attributes (beyond permissions)
bash
lsattr file                # list attributes
sudo chattr +i file        # immutable: cannot be modified, deleted or renamed, even by root
sudo chattr -i file        # remove immutable
sudo chattr +a file        # append-only

If you get "Operation not permitted" as root, check lsattr.

11. Checking effective access
bash
ls -l file                       # mode, owner, group
ls -ld dir                       # the directory itself, not its contents
stat file                        # full details, including octal mode
stat -c '%a %U:%G %n' file       # compact: 644 alice:developers file
namei -l /path/to/file           # permissions of every component in the path
test -r file && echo readable    # also -w, -x
sudo -u alice test -w file && echo "alice can write"
12. Finding files by permission
bash
find . -perm 644                  # exactly 644
find . -perm -644                 # at least these bits set
find . -perm /022                 # any of these bits set (group or other write)
find . -type f -perm 777          # world-writable files with all bits
find . -type f -perm -o+w         # files writable by others
find . -user alice                # owned by a user
find . -group developers          # owned by a group
find . -nouser -o -nogroup        # orphaned files (owner or group deleted)
find . -type f -executable        # executable files
13. Standard permission recommendations
Item	Mode	Owner
Regular files	644	user
Directories	755	user
Executable scripts	755	user
Private files	600	user
Private directories	700	user
~/.ssh	700	user
~/.ssh/authorized_keys	600	user
~/.ssh/id_rsa (private key)	600	user
/etc/passwd, /etc/group	644	root
/etc/shadow, /etc/gshadow	640	root:shadow
/etc/sudoers	440	root
/tmp	1777	root
Home directories	750 or 755	user

Principles:

Grant the least privilege needed.
Prefer group permissions over 777. Avoid 777 almost always.
Use find with -type d and -type f rather than one chmod -R for everything.
Do not run chmod -R or chown -R on /, /etc, /usr, or /var. This can break the system.
Prefer X (capital) in recursive symbolic modes.
14. Troubleshooting
Symptom	Likely cause	Check
"Permission denied" opening a file	Missing r/w on the file, or missing x on a parent directory	namei -l path
Cannot cd into a directory	Missing x on the directory	ls -ld dir
Cannot delete a file	No w on the directory, or sticky bit set	ls -ld dir
Script will not run	No x bit, wrong shebang, or noexec mount	ls -l, mount | grep noexec
Root gets "Operation not permitted"	Immutable attribute, read-only mount, or SELinux/AppArmor	lsattr, mount, getenforce
New group membership not working	Session not refreshed	Log out and in, or newgrp
Permissions look right but access is denied	ACL mask, SELinux or AppArmor	getfacl, ls -Z, aa-status
15. Quick cheat sheet
Task	Command
Show permissions	ls -l / stat file
Set numeric mode	chmod 644 file
Add execute for owner	chmod u+x file
Remove access for others	chmod o-rwx file
Fix a tree sensibly	chmod -R u+rwX,g+rX,o-rwx dir
Change owner and group	chown user:group file
Recursive ownership	chown -R user:group dir
Set setgid on a directory	chmod g+s dir
Set sticky bit	chmod +t dir
Show umask	umask
Show ACL	getfacl file
Add ACL entry	setfacl -m u:alice:rw file
Show path permissions	namei -l /path
Find setuid files	find / -perm -4000 -type f 2>/dev/null
