include_guard(GLOBAL)

function(_phu_skip_juce_module_precompiled_headers)
    get_property(_juce_modules GLOBAL PROPERTY _juce_module_names)
    foreach(_juce_module IN LISTS _juce_modules)
        if(NOT TARGET "${_juce_module}")
            continue()
        endif()

        get_target_property(_juce_module_sources
            "${_juce_module}" INTERFACE_JUCE_MODULE_SOURCES)
        if(_juce_module_sources)
            set_source_files_properties(${_juce_module_sources}
                PROPERTIES SKIP_PRECOMPILE_HEADERS ON)
        endif()
    endforeach()
endfunction()

function(_phu_add_precompiled_header TARGET SEGMENT)
    if(NOT TARGET "${TARGET}")
        message(FATAL_ERROR "Cannot add ${SEGMENT} PCH: target '${TARGET}' does not exist")
    endif()

    if(SEGMENT STREQUAL "juce")
        # JUCE module implementation files must include their own module header first.
        _phu_skip_juce_module_precompiled_headers()
    endif()

    set(_template "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/pch/${SEGMENT}_pch.h.in")
    set(_output_directory "${CMAKE_CURRENT_BINARY_DIR}/cmake_pch")
    set(_output "${_output_directory}/${SEGMENT}_pch.h")

    file(MAKE_DIRECTORY "${_output_directory}")
    configure_file("${_template}" "${_output}" COPYONLY)

    target_precompile_headers("${TARGET}" PRIVATE
        "$<$<COMPILE_LANGUAGE:CXX>:${_output}>"
    )
endfunction()

function(phu_add_juce_pch TARGET)
    _phu_add_precompiled_header("${TARGET}" juce)
endfunction()

function(phu_add_catch2_pch TARGET)
    _phu_add_precompiled_header("${TARGET}" catch2)
endfunction()
