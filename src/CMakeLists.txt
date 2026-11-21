# Copyright 2018-2021 Camilo Higuita <milo.h@aol.com>
# Copyright 2018-2021 Nitrux Latinoamericana S.C.
#
# SPDX-License-Identifier: GPL-3.0-or-later

remove_definitions(-DQT_NO_CAST_FROM_ASCII -DQT_STRICT_ITERATORS -DQT_NO_CAST_FROM_BYTEARRAY -DQT_NO_URL_CAST_FROM_STRING)

set(project_SRCS
    code/main.cpp)

qt_add_executable(${PROJECT_NAME}
    ${project_SRCS})

qt_policy(SET QTP0001 NEW)
qt_policy(SET QTP0004 NEW)

qt_add_qml_module(${PROJECT_NAME} URI app.maui.agenda
    NO_PLUGIN
    RESOURCE_PREFIX /
    NO_IMPORT_SCAN
    QML_FILES
    controls/main.qml
    controls/CalendarSidebar.qml
    controls/AgendaDialogs.qml
    controls/SearchView.qml
    controls/YearView.qml
    controls/MonthView.qml
    controls/WeekView.qml
    controls/WeekdayTabBar.qml
    controls/AgendaView.qml
    controls/DayView.qml
    controls/DayTimeline.qml
    controls/TasksView.qml)

target_compile_options(${PROJECT_NAME} PRIVATE -Wno-missing-include-dirs)

target_compile_definitions(${PROJECT_NAME}
    PRIVATE $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>)

target_link_libraries(${PROJECT_NAME}
    PRIVATE
    MauiKit4
    MauiKit4::Calendar
    MauiKit4::Accounts
    MauiKit4::FileBrowsing

    Qt6::Core
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Widgets

    KF6::CoreAddons
    KF6::I18n
    KF6::I18nQml)

install(TARGETS ${PROJECT_NAME} ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})

target_precompile_headers(${PROJECT_NAME} PRIVATE
    <QDebug>
    <QFileInfo>
    <QGuiApplication>
    <QQmlEngine>
    <QQuickWindow>
)
