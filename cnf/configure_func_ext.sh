# Some extra compile/link tests

# checkvar symbol name includes
# We use try_link here instead of try_compile to be sure we have the
# variable in question not only declared but also present somewhere in the libraries.
checkvar() {
	require 'cc'
	mstart "Checking for $2"
	if not hinted "$1" 'found' 'missing'; then
		try_start
		try_includes $3
		try_add "void foo() { };"
		try_add "int main() { foo($2); return 0; }"
		try_link
		resdef $1 'found' 'missing'
	fi
}

checkintdefined() {
	mstart "Checking whether $2 is defined"
	if not hinted "$1" 'yes' 'no'; then
		try_start
		try_includes $3
		try_add "int i = $2;"
		try_compile
		resdef $1 'yes' 'no'
	fi
}

checkvar d_syserrlst sys_errlist 'stdio.h'
checkvar d_sysernlst sys_errnolist 'stdio.h'
checkvar d_tzname tzname 'time.h'

checkintdefined d_dbl_dig DBL_DIG 'limits.h float.h'
checkintdefined d_ldbl_dig LDBL_DIG 'limits.h float.h'
checkintdefined d_scm_rights SCM_RIGHTS 'sys/socket.h sys/un.h'

mstart "Checking whether closedir is void"
if [ "$d_closedir" = 'define' ]; then
	if not hinted d_void_closedir 'yes' 'no'; then
		try_start
		try_includes 'sys/types.h' 'dirent.h'
		try_add "int main() { return closedir(NULL); }"
		try_compile
		resdef d_void_closedir 'yes' 'no'
	fi
else
	define d_void_closedir 'undef'
	result 'irrelevant'
fi

mstart "Checking whether prctl supports PR_SET_NAME"
if [ "$d_prctl" = 'define' ]; then
	if not hinted d_prctl_set_name 'yes' 'no'; then
		try_start
		try_includes 'sys/prctl.h'
		try_add "int main (int argc, char *argv[]) {"
		try_add "	return (prctl (PR_SET_NAME, \"Test\"));"
		try_add "}"
		try_compile
		resdef d_prctl_set_name 'yes' 'no' 
	fi
else
	define d_prctl_set_name 'undef'
	result 'irrelevant'
fi

mstart "Checking FD_SET macros"
if not hinted d_fd_macros 'found' 'missing'; then
	try_start
	try_includes sys/time.h sys/types.h unistd.h
	try_cat <<END
#if defined(FD_SET) && defined(FD_CLR) && defined(FD_ISSET) && defined(FD_ZERO)
#else
#error missing
#endif
END
	try_compile
	resdef d_fd_macros 'found' 'missing'
fi

mstart "Checking if we're using GNU libc"
if not hinted d_gnulibc 'yes' 'no'; then
	try_start
	try_add '#include <stdio.h>'
	try_add "#ifndef __GLIBC__"
	try_add "#error here"
	try_add "#endif"
	try_compile
	resdef d_gnulibc 'yes' 'no'
fi

mstart "Guessing setlocale output format"
case "$arch" in
	*-musl-*)
		result "musl (positional)"
		define d_perl_lc_all_uses_name_value_pairs 'undef'
		define d_perl_lc_all_category_positions_init 'define'
		define d_perl_lc_all_separator 'define'
		define perl_lc_all_separator '";"'
		define perl_lc_all_category_positions_init '{ 0, 1, 2, 3, 4, 5 }'
		;;
	*)
		hinted perl_lc_all_category_positions_init || result "glibc (name-value)"
		define d_perl_lc_all_uses_name_value_pairs 'define'
		define d_perl_lc_all_category_positions_init 'undef'
		define d_perl_lc_all_separator 'undef'
		define perl_lc_all_separator ''
		define perl_lc_all_category_positions_init ''
		;;
esac
