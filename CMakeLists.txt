cmake_minimum_required(VERSION 2.8)
add_executable(rastertotmir
	filter/ecoPrint-ECO-5890.c
)
target_link_libraries(rastertotmir cupsimage cups)
