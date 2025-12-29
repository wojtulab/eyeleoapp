cmake_minimum_required(VERSION 3.14)

if(POLICY CMP0074)
    cmake_policy(SET CMP0074 NEW)
endif()

project(EyeLeo VERSION 1.3.6)

# PugiXml dependency
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/libs/pugixml/CMakeLists.txt")
    add_subdirectory("libs/pugixml")
else()
    message(STATUS "PugiXml submodule not found, downloading via FetchContent...")
    include(FetchContent)
    FetchContent_Declare(
        pugixml
        GIT_REPOSITORY https://github.com/zeux/pugixml.git
        GIT_TAG        v1.13
    )
    FetchContent_MakeAvailable(pugixml)
endif()

add_subdirectory("libs/activity-monitor")

set(SOURCE_FILES_FOLDER ${CMAKE_CURRENT_SOURCE_DIR}/source/code)
add_executable(EyeLeo WIN32 ${SOURCE_FILES_FOLDER}/main.cpp)

add_dependencies(EyeLeo activity-monitor)

# Common compilation defines/options
if(MSVC)
    target_compile_definitions(EyeLeo PRIVATE
        -D_CRT_SECURE_NO_WARNINGS
        -D_UNICODE
        -DUNICODE)

    target_compile_options(EyeLeo PRIVATE /W4)
    string(REGEX REPLACE "/W3" "" CMAKE_CXX_FLAGS ${CMAKE_CXX_FLAGS}) # remove /W3, because we add /W4

    # Multithreaded dll CRT
    target_compile_options(EyeLeo PRIVATE $<$<CONFIG:DEBUG>:/MDd>)
    target_compile_options(EyeLeo PRIVATE $<$<CONFIG:RELEASE>:/MD>)
else()
    target_compile_options(EyeLeo PRIVATE -Wall -Wextra -Wpedantic)
endif()

set_target_properties(EyeLeo PROPERTIES
        CXX_STANDARD 14
        CXX_STANDARD_REQUIRED ON)

# wxWidgets dependency
option(EYELEO_USE_FETCHCONTENT_WX "Force use of FetchContent for wxWidgets" OFF)

if(NOT EYELEO_USE_FETCHCONTENT_WX)
    find_package(wxWidgets QUIET COMPONENTS core base adv)
endif()

if(wxWidgets_FOUND)
    message(STATUS "Found installed wxWidgets: ${wxWidgets_VERSION}")
    target_include_directories(EyeLeo PRIVATE ${wxWidgets_INCLUDE_DIRS})
    target_link_libraries(EyeLeo PRIVATE ${wxWidgets_LIBRARIES})

    target_compile_definitions(EyeLeo PRIVATE
        -D__WXMSW__
        -DwxUSE_TASKBARICON_BALLOONS)
else()
    message(STATUS "wxWidgets not found, downloading and building via FetchContent...")
    include(FetchContent)
    FetchContent_Declare(
        wxWidgets
        GIT_REPOSITORY https://github.com/wxWidgets/wxWidgets.git
        GIT_TAG        v3.2.2
    )

    set(wxBUILD_SHARED OFF CACHE BOOL "" FORCE)
    set(wxBUILD_SAMPLES OFF CACHE BOOL "" FORCE)
    set(wxBUILD_TESTS OFF CACHE BOOL "" FORCE)
    set(wxBUILD_DEMOS OFF CACHE BOOL "" FORCE)
    set(wxBUILD_PRECOMP ON CACHE BOOL "" FORCE)

    FetchContent_MakeAvailable(wxWidgets)

    target_link_libraries(EyeLeo PRIVATE wx::core wx::base wx::adv)

    # wxWidgets targets usually define __WXMSW__, but we need our custom define
    target_compile_definitions(EyeLeo PRIVATE
        -DwxUSE_TASKBARICON_BALLOONS)
endif()

target_compile_definitions(EyeLeo PRIVATE
        -D$<$<CONFIG:DEBUG>:__WXDEBUG__>)

# PugiXml linking
target_link_libraries(EyeLeo PRIVATE pugixml)

target_compile_definitions(pugixml PUBLIC
        -DPUGIXML_WCHAR_MODE)

# Source files
target_sources(EyeLeo PRIVATE 
    ${SOURCE_FILES_FOLDER}/activity_monitor.cpp
    ${SOURCE_FILES_FOLDER}/activity_monitor.h
    ${SOURCE_FILES_FOLDER}/beforepause_wnd.cpp
    ${SOURCE_FILES_FOLDER}/beforepause_wnd.h
    ${SOURCE_FILES_FOLDER}/bigpause_wnd.cpp
    ${SOURCE_FILES_FOLDER}/bigpause_wnd.h
    ${SOURCE_FILES_FOLDER}/debug_wnd.cpp
    ${SOURCE_FILES_FOLDER}/debug_wnd.h
    ${SOURCE_FILES_FOLDER}/excercises.cpp
    ${SOURCE_FILES_FOLDER}/excercises.h
    ${SOURCE_FILES_FOLDER}/image_resources.cpp
    ${SOURCE_FILES_FOLDER}/image_resources.h
    ${SOURCE_FILES_FOLDER}/language_set.cpp
    ${SOURCE_FILES_FOLDER}/language_set.h
    ${SOURCE_FILES_FOLDER}/logging.cpp
    ${SOURCE_FILES_FOLDER}/logging.h
    ${SOURCE_FILES_FOLDER}/main.h
    ${SOURCE_FILES_FOLDER}/minipause_wnd.cpp
    ${SOURCE_FILES_FOLDER}/minipause_wnd.h
    ${SOURCE_FILES_FOLDER}/notification_wnd.cpp
    ${SOURCE_FILES_FOLDER}/notification_wnd.h
    ${SOURCE_FILES_FOLDER}/oscapabilities.cpp
    ${SOURCE_FILES_FOLDER}/oscapabilities.h
    ${SOURCE_FILES_FOLDER}/settings.cpp
    ${SOURCE_FILES_FOLDER}/settings.h
    ${SOURCE_FILES_FOLDER}/settings_wnd.cpp
    ${SOURCE_FILES_FOLDER}/settings_wnd.h
    ${SOURCE_FILES_FOLDER}/task_mgr.cpp
    ${SOURCE_FILES_FOLDER}/task_mgr.h
    ${SOURCE_FILES_FOLDER}/timeloc.cpp
    ${SOURCE_FILES_FOLDER}/timeloc.h
    ${SOURCE_FILES_FOLDER}/waiting_wnd.cpp
    ${SOURCE_FILES_FOLDER}/waiting_wnd.h)

if(WIN32)
    target_link_libraries(EyeLeo PRIVATE
        comctl32.lib
        winmm.lib
        rpcrt4.lib
        Wtsapi32.lib)
endif()

# post-build copy
add_custom_command(TARGET EyeLeo POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy
    $<TARGET_FILE:EyeLeo> ${CMAKE_SOURCE_DIR}/bin/EyeLeo.exe
    COMMAND ${CMAKE_COMMAND} -E copy
    $<TARGET_FILE:activity-monitor> ${CMAKE_SOURCE_DIR}/bin/activity-monitor.dll)

# set icon
if(WIN32)
    add_custom_command(TARGET EyeLeo POST_BUILD
        COMMAND ${CMAKE_SOURCE_DIR}/tools/ReplaceVistaIcon.exe
        ${CMAKE_SOURCE_DIR}/bin/EyeLeo.exe ${CMAKE_SOURCE_DIR}/source/resource/icon.ico)
endif()
