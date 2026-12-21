# vim: set ts=4 sw=4 et:
#
# This hook executes the following tasks:
#   - Looks on non -devel packages for files that should be in the -devel package
#   - Searches for solinks (.so) and archives (.a) on opt/lib
#   - Searches for executables in opt/bin that end with -config and a respective manpage

hook() {
    local solink archive

    if [[ "$pkgname" == *"-devel" ]]; then
        return 0
    fi

    if [[ "$subpackages" != *"-devel" ]]; then
        return 0
    fi

    for f in $(find $PKGDESTDIR -type d); do
        case "${f#$PKGDESTDIR}" in
            /opt/include)
                msg_warn "opt/include should be in -devel package\n"
                ;;
            /opt/share/pkgconfig)
                msg_warn "opt/share/pkgconfig should be in -devel package\n"
                ;;
            /opt/lib/pkgconfig)
                msg_warn "opt/lib/pkgconfig should be in -devel package\n"
                ;;
            /opt/share/vala)
                msg_warn "opt/share/vala should be in -devel package\n"
                ;;
            /opt/share/gir-1.0)
                msg_warn "opt/share/gir-1.0 should be in -devel package\n"
                ;;
            /opt/share/man/man3)
                msg_warn "opt/share/man/man3 should be in -devel package\n"
                ;;
            /opt/share/aclocal)
                msg_warn "opt/share/aclocal should be in -devel package\n"
                ;;
            /opt/share/cmake)
                msg_warn "opt/share/cmake should be in -devel package\n"
                ;;
            /opt/lib/cmake)
                msg_warn "opt/lib/cmake should be in -devel package\n"
                ;;
            /opt/share/gtk-doc)
                msg_warn "opt/share/gtk-doc should be in -devel package\n"
                ;;
            /opt/lib/qt5/mkspecs)
                msg_warn "opt/lib/qt5/mkspecs should be in -devel package\n"
                ;;
        esac
    done

    if [ -n "$(find $PKGDESTDIR/opt/lib -maxdepth 1 -type l -iname '*.so' 2>/dev/null)" ]; then
        solink=1
    fi

    if [ -n "$(find $PKGDESTDIR/opt/lib -maxdepth 1 -type f -iname '*.a' 2>/dev/null)" ]; then
        archive=1
    fi

    if [ -d $PKGDESTDIR/opt/bin ]; then
        for x in $(find $PKGDESTDIR/opt/bin -type f -iname '*-config'); do
            msg_warn "${x#$PKGDESTDIR\/} should be in -devel package\n"
        done
    fi

    if [ -d $PKGDESTDIR/opt/man/man1 ]; then
        for m in $(find $PKGDESTDIR/opt/man/man1 -type f -iname '*-config.1'); do
            msg_warn "${m#$PKGDESTDIR\/} should be in -devel package\n"
        done
    fi

    if [ -n "$solink" ]; then
        msg_warn "opt/lib/*.so should be in -devel package\n"
    fi

    if [ -n "$archive" ]; then
        msg_warn "opt/lib/*.a should be in -devel package\n"
    fi
}
