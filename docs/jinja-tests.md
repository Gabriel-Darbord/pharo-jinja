# Tests of Jinja that are left out

The [comparison](comparison.md) runs the tests of Jinja 3.1.6 in Python and does their
templates again in Pharo. It takes 470 tests, with 902 templates and expressions.
The 206 tests below are left out. A test with parameters counts once here for all of
them.

`comparison/left_out.py` writes this page.

## The asynchronous part of Jinja

- `test_api.py::test_overlay_enable_async`
- `test_async.py::test_basic_async`
- `test_async.py::test_await_on_calls`
- `test_async.py::test_await_on_calls_normal_render`
- `test_async.py::test_await_and_macros`
- `test_async.py::test_async_blocks`
- `test_async.py::test_async_generate`
- `test_async.py::test_async_iteration_in_templates`
- `test_async.py::test_async_iteration_in_templates_extended`
- `test_async.py::TestAsyncImports::test_context_imports`
- `test_async.py::TestAsyncImports::test_trailing_comma`
- `test_async.py::TestAsyncImports::test_exports`
- `test_async.py::TestAsyncImports::test_import_with_globals`
- `test_async.py::TestAsyncImports::test_import_with_globals_override`
- `test_async.py::TestAsyncImports::test_from_import_with_globals`
- `test_async.py::TestAsyncIncludes::test_context_include`
- `test_async.py::TestAsyncIncludes::test_choice_includes`
- `test_async.py::TestAsyncIncludes::test_include_ignoring_missing`
- `test_async.py::TestAsyncIncludes::test_context_include_with_overrides`
- `test_async.py::TestAsyncIncludes::test_unoptimized_scopes`
- `test_async.py::TestAsyncIncludes::test_unoptimized_scopes_autoescape`
- `test_async.py::TestAsyncForLoop::test_simple`
- `test_async.py::TestAsyncForLoop::test_else`
- `test_async.py::TestAsyncForLoop::test_empty_blocks`
- `test_async.py::TestAsyncForLoop::test_context_vars`
- `test_async.py::TestAsyncForLoop::test_cycling`
- `test_async.py::TestAsyncForLoop::test_lookaround`
- `test_async.py::TestAsyncForLoop::test_changed`
- `test_async.py::TestAsyncForLoop::test_scope`
- `test_async.py::TestAsyncForLoop::test_varlen`
- `test_async.py::TestAsyncForLoop::test_noniter`
- `test_async.py::TestAsyncForLoop::test_recursive`
- `test_async.py::TestAsyncForLoop::test_recursive_lookaround`
- `test_async.py::TestAsyncForLoop::test_recursive_depth0`
- `test_async.py::TestAsyncForLoop::test_recursive_depth`
- `test_async.py::TestAsyncForLoop::test_looploop`
- `test_async.py::TestAsyncForLoop::test_reversed_bug`
- `test_async.py::TestAsyncForLoop::test_loop_errors`
- `test_async.py::TestAsyncForLoop::test_loop_filter`
- `test_async.py::TestAsyncForLoop::test_scoped_special_var`
- `test_async.py::TestAsyncForLoop::test_scoped_loop_var`
- `test_async.py::TestAsyncForLoop::test_recursive_empty_loop_iter`
- `test_async.py::TestAsyncForLoop::test_call_in_loop`
- `test_async.py::TestAsyncForLoop::test_scoping_bug`
- `test_async.py::TestAsyncForLoop::test_unpacking`
- `test_async.py::TestAsyncForLoop::test_recursive_loop_filter`
- `test_async.py::TestAsyncForLoop::test_nonrecursive_loop_filter`
- `test_async.py::TestAsyncForLoop::test_bare_async`
- `test_async.py::TestAsyncForLoop::test_awaitable_property_slicing`
- `test_async.py::test_namespace_awaitable`
- `test_async.py::test_chainable_undefined_aiter`
- `test_async.py::test_native_async`
- `test_async.py::test_native_list_async`
- `test_async.py::test_getitem_after_filter`
- `test_async.py::test_getitem_after_call`
- `test_async.py::test_basic_generate_async`
- `test_async.py::test_include_generate_async`
- `test_async.py::test_blocks_generate_async`
- `test_async.py::test_async_extend`
- `test_async_filters.py::test_first`
- `test_async_filters.py::test_groupby`
- `test_async_filters.py::test_groupby_case`
- `test_async_filters.py::test_groupby_tuple_index`
- `test_async_filters.py::test_groupby_multidot`
- `test_async_filters.py::test_join_env_int`
- `test_async_filters.py::test_join_string_list`
- `test_async_filters.py::test_join_attribute`
- `test_async_filters.py::test_simple_reject`
- `test_async_filters.py::test_bool_reject`
- `test_async_filters.py::test_simple_select`
- `test_async_filters.py::test_bool_select`
- `test_async_filters.py::test_simple_select_attr`
- `test_async_filters.py::test_simple_map`
- `test_async_filters.py::test_map_sum`
- `test_async_filters.py::test_attribute_map`
- `test_async_filters.py::test_empty_map`
- `test_async_filters.py::test_sum`
- `test_async_filters.py::test_sum_attributes`
- `test_async_filters.py::test_sum_attributes_nested`
- `test_async_filters.py::test_sum_attributes_tuple`
- `test_async_filters.py::test_slice`
- `test_async_filters.py::test_unique_with_async_gen`
- `test_async_filters.py::test_custom_async_filter`
- `test_async_filters.py::test_custom_async_iteratable_filter`

## No template: the test calls an object of Jinja from Python

- `test_api.py::TestExtendedAPI::test_cycler`
- `test_api.py::TestUndefined::test_undefined_and_special_attributes`
- `test_api.py::TestUndefined::test_undefined_attribute_error`
- `test_api.py::TestUndefined::test_none_gives_proper_error`
- `test_api.py::TestUndefined::test_object_repr`
- `test_ext.py::TestNewstyleInternationalization::test_num_called_num`
- `test_filters.py::TestFilter::test_filter_calling`
- `test_regression.py::TestBug::test_grouper_repr`
- `test_regression.py::TestBug::test_markup_and_chainable_undefined`
- `test_runtime.py::test_loopcontext0`
- `test_runtime.py::test_loopcontext1`
- `test_runtime.py::test_loopcontext2`
- `test_tests.py::test_is_filter`
- `test_tests.py::test_is_test`
- `test_utils.py::TestHelpers::test_autoescape_select`
- `test_utils.py::TestEscapeUrlizeTarget::test_escape_urlize_target`
- `test_utils.py::TestEscapeUrlizeTarget::test_urlize_mail_mastodon`
- `test_utils.py::TestLoremIpsum::test_lorem_ipsum_markup`
- `test_utils.py::TestLoremIpsum::test_lorem_ipsum_html`
- `test_utils.py::TestLoremIpsum::test_lorem_ipsum_n`
- `test_utils.py::TestLoremIpsum::test_lorem_ipsum_min`
- `test_utils.py::TestLoremIpsum::test_lorem_ipsum_max`

## The environment that answers objects of Python instead of a text

- `test_nativetypes.py::test_is_defined_native_return`
- `test_nativetypes.py::test_undefined_native_return`
- `test_nativetypes.py::test_adding_undefined_native_return`
- `test_nativetypes.py::test_cast_int`
- `test_nativetypes.py::test_list_add`
- `test_nativetypes.py::test_multi_expression_add`
- `test_nativetypes.py::test_loops`
- `test_nativetypes.py::test_loops_with_ints`
- `test_nativetypes.py::test_loop_look_alike`
- `test_nativetypes.py::test_booleans`
- `test_nativetypes.py::test_variable_dunder`
- `test_nativetypes.py::test_constant_dunder`
- `test_nativetypes.py::test_constant_dunder_to_string`
- `test_nativetypes.py::test_string_literal_var`
- `test_nativetypes.py::test_string_top_level`
- `test_nativetypes.py::test_tuple_of_variable_strings`
- `test_nativetypes.py::test_concat_strings_with_quotes`
- `test_nativetypes.py::test_no_intermediate_eval`
- `test_nativetypes.py::test_spontaneous_env`
- `test_nativetypes.py::test_leading_spaces`
- `test_nativetypes.py::test_macro`
- `test_nativetypes.py::test_block`

## Helpers of the inside of Jinja

- `test_utils.py::TestLRUCache::test_simple`
- `test_utils.py::TestLRUCache::test_values`
- `test_utils.py::TestLRUCache::test_values_empty`
- `test_utils.py::TestLRUCache::test_pickleable`
- `test_utils.py::TestLRUCache::test_copy`
- `test_utils.py::TestLRUCache::test_clear`
- `test_utils.py::TestLRUCache::test_repr`
- `test_utils.py::TestLRUCache::test_items`
- `test_utils.py::TestLRUCache::test_setdefault`
- `test_utils.py::TestHelpers::test_object_type_repr`
- `test_utils.py::test_missing`
- `test_utils.py::test_consume`
- `test_utils.py::test_pickle_missing`
- `test_utils.py::test_copy_missing`

## Templates compiled to modules of Python

- `test_loader.py::TestModuleLoader::test_log`
- `test_loader.py::TestModuleLoader::test_deflated_zip_compile`
- `test_loader.py::TestModuleLoader::test_stored_zip_compile`
- `test_loader.py::TestModuleLoader::test_filesystem_compile`
- `test_loader.py::TestModuleLoader::test_weak_references`
- `test_loader.py::TestModuleLoader::test_choice_loader`
- `test_loader.py::TestModuleLoader::test_prefix_loader`
- `test_loader.py::TestModuleLoader::test_path_as_pathlib`
- `test_loader.py::TestModuleLoader::test_supports_pathlib_in_list_of_paths`

## Templates in a package of Python

- `test_loader.py::test_package_dir_source`
- `test_loader.py::test_package_dir_list`
- `test_loader.py::test_package_file_source`
- `test_loader.py::test_package_file_list`
- `test_loader.py::test_package_zip_source`
- `test_loader.py::test_package_zip_list`
- `test_loader.py::test_package_zip_omit_curdir`
- `test_loader.py::test_pep_451_import_hook`
- `test_loader.py::test_package_loader_no_dir`

## An extension made in Python

- `test_ext.py::TestExtensions::test_extension_nodes`
- `test_ext.py::TestExtensions::test_contextreference_node_passes_context`
- `test_ext.py::TestExtensions::test_contextreference_node_can_pass_locals`
- `test_ext.py::TestExtensions::test_preprocessor_extension`
- `test_ext.py::TestExtensions::test_streamfilter_extension`
- `test_ext.py::TestScope::test_basic_scope_behavior`
- `test_ext.py::TestAutoEscape::test_overlay_scopes`

## The code in Python that the compiler makes

- `test_compile.py::test_filters_deterministic`
- `test_compile.py::test_import_as_with_context_deterministic`
- `test_compile.py::test_top_level_set_vars_unpacking_deterministic`
- `test_compile.py::test_loop_set_vars_unpacking_deterministic`
- `test_compile.py::test_block_set_vars_unpacking_deterministic`
- `test_compile.py::test_undefined_import_curly_name`

## The inside of the compiler

- `test_idtracking.py::test_basics`
- `test_idtracking.py::test_complex`
- `test_idtracking.py::test_if_branching_stores`
- `test_idtracking.py::test_if_branching_stores_undefined`
- `test_idtracking.py::test_if_branching_multi_scope`
- `test_nodes.py::test_template_hash`

## The inside of the lexer

- `test_lexnparse.py::TestTokenStream::test_simple`
- `test_lexnparse.py::TestTokenStream::test_iter`
- `test_lexnparse.py::TestLexer::test_operators`
- `test_lexnparse.py::TestLexer::test_lineno_with_strip`

## A class of Python in the place of one of Jinja

- `test_api.py::TestLowLevel::test_custom_code_generator`
- `test_api.py::TestLowLevel::test_custom_context`
- `test_regression.py::TestBug::test_custom_context`

## The cache for the bytecode of Python

- `test_bytecode_cache.py::TestByteCodeCache::test_simple`
- `test_bytecode_cache.py::TestMemcachedBytecodeCache::test_dump_load`
- `test_bytecode_cache.py::TestMemcachedBytecodeCache::test_exception`

## The stack of Python

- `test_debug.py::TestDebug::test_regular_syntax_error`
- `test_debug.py::TestDebug::test_pickleable_syntax_error`
- `test_debug.py::TestDebug::test_local_extraction`

## The interface in Python of extensions

- `test_ext.py::TestExtensions::test_identifier`
- `test_ext.py::TestExtensions::test_rebinding`
- `test_ext.py::TestExtensions::test_extension_ordering`

## A loader that can not list its templates

- `test_loader.py::TestLoaders::test_filesystem_loader_overlapping_names`
- `test_loader.py::TestLoaders::test_function_loader`
- `test_loader.py::TestLoaders::test_caching`

## Copies and pickles of Python objects

- `test_runtime.py::test_undefined_copy`
- `test_runtime.py::test_undefined_deepcopy`
- `test_runtime.py::test_undefined_pickle`

## A template asked for with something else than one name

- `test_api.py::TestExtendedAPI::test_get_template_undefined`

## A class for undefined values made in Python

- `test_api.py::TestUndefined::test_logging_undefined`

## A setting of a filter for all templates: urlize.rel

- `test_filters.py::TestFilter::test_urlize_rel_policy`

## The inside of a loader

- `test_loader.py::TestLoaders::test_split_template_path`

## Pickle

- `test_pickle.py::test_environment`

## Taken in part

These tests also have a template that needs something of Python. The others in the same
test are compared.

- `test_api.py::TestExtendedAPI::test_expressions`: Undefined of Python
- `test_filters.py::TestFilter::test_json_dump`: a setting of a filter for all templates: json.dumps_function, json.dumps_kwargs
- `test_api.py::TestExtendedAPI::test_template_passthrough`: a template asked for with something else than one name
- `test_tests.py::TestTestsCase::test_types`: complex of Python
- `test_security.py::TestSandbox::test_binary_operator_intercepting`: operators that a class of Python takes over
- `test_security.py::TestSandbox::test_unary_operator_intercepting`: operators that a class of Python takes over
- `test_core_tags.py::TestSet::test_namespace_redefined`: type of Python
- `test_security.py::TestSandbox::test_attr_filter`: type of Python
