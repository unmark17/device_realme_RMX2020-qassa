#!/system/bin/sh
# Performance profiles for Realme C3 / Narzo 10A (RMX2020, MT6768 / Helio G70)
# 0 = Balanced, 1 = Power Saving (Battery), 2 = Performance (matches RealmeParts)

case $1 in
0)
	# Balanced profile
	echo 0 >/sys/module/ged/parameters/gx_game_mode
	echo 0 >/sys/module/ged/parameters/gx_force_cpu_boost

	echo 0 >/proc/cpufreq/cpufreq_power_mode
	echo 0 >/proc/cpufreq/cpufreq_cci_mode

	# Set sched to hybrid (HMP,EAS)
	echo 2 >/sys/devices/system/cpu/eas/enable

	echo 10000 >/sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us
	echo 10000 >/sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us

	echo 0-3 >/dev/cpuset/background/cpus
	echo 0-5 >/dev/cpuset/system-background/cpus
	echo 0-7 >/dev/cpuset/restricted/cpus

	echo 0 >/proc/gpufreq/gpufreq_opp_freq

	echo 1 >/proc/ppm/enabled

	# Big cluster (MT6768: 2x Cortex-A75 850MHz - 2000MHz)
	echo 1 2000000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 1 850000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq

	# LITTLE cluster (MT6768: 6x Cortex-A55 500MHz - 1700MHz)
	echo 0 1700000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 0 500000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq
	;;
1)
	# Power saving / Battery profile
	echo 0 >/sys/module/ged/parameters/gx_game_mode
	echo 0 >/sys/module/ged/parameters/gx_force_cpu_boost

	echo 1 >/proc/cpufreq/cpufreq_power_mode
	echo 0 >/proc/cpufreq/cpufreq_cci_mode

	# Force sched to EAS
	echo 1 >/sys/devices/system/cpu/eas/enable

	echo 1000 >/sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us
	echo 10000 >/sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us

	echo 0-3 >/dev/cpuset/background/cpus
	echo 0-5 >/dev/cpuset/system-background/cpus
	echo 0-4 >/dev/cpuset/restricted/cpus

	echo 299000 >/proc/gpufreq/gpufreq_opp_freq

	echo 1 >/proc/ppm/enabled

	# Big cluster capped for battery saving (MT6768 OPP)
	echo 1 998000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 1 850000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq

	# LITTLE cluster capped for battery saving (MT6768 OPP)
	echo 0 999000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 0 500000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq
	;;
2)
	# Performance profile
	echo 1 >/sys/module/ged/parameters/gx_game_mode
	echo 1 >/sys/module/ged/parameters/gx_force_cpu_boost

	echo 3 >/proc/cpufreq/cpufreq_power_mode
	echo 1 >/proc/cpufreq/cpufreq_cci_mode

	# Force sched to HMP for maximum responsiveness
	echo 0 >/sys/devices/system/cpu/eas/enable

	echo 50000 >/sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us
	echo 0 >/sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us

	# Cpusets
	echo 0 >/dev/cpuset/background/cpus
	echo 0-3 >/dev/cpuset/system-background/cpus
	echo 0-3 >/dev/cpuset/restricted/cpus

	# Lock max GPU frequency (MT6768 OPP)
	echo 823000 >/proc/gpufreq/gpufreq_opp_freq

	echo 1 >/proc/ppm/enabled

	# Big cluster boosted (MT6768 OPP: 1800MHz - 2000MHz)
	echo 1 2000000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 1 1800000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq

	# LITTLE cluster boosted (MT6768 OPP: 1500MHz - 1700MHz)
	echo 0 1700000 >/proc/ppm/policy/hard_userlimit_max_cpu_freq
	echo 0 1500000 >/proc/ppm/policy/hard_userlimit_min_cpu_freq
	;;
esac
