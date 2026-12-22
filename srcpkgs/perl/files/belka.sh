# Belka: hints for Perl's Configure, copied to hints/belka.sh.
#
# Belka's compiler is gcc, with the illumos link editor behind it. Shared
# objects are made with cc -shared, and a module takes perl's own symbols
# from the program that loads it, which exports them all by itself.

cc='cc'
ld='cc'
usedl='define'
dlsrc='dl_dlopen.xs'
dlext='so'
cccdlflags='-fPIC'
lddlflags='-shared'
ccdlflags=' '

# Everything is in libc, but for the maths library.
libswanted='m pthread'
libpth='/usr/lib64'
glibpth='/usr/lib64'

# nm prints System V's table, which Configure does not read.
usenm='false'
usemymalloc='n'

# Perl builds with -std=c99, which leaves out what POSIX and X/Open add
# to the C library.
ccflags="-D_GNU_SOURCE $ccflags"
