# WordPress catalog

Read with catalog.md; this file adds what is specific to WordPress.

## Access control

- A nonce check used as the permission check. A nonce proves the request came from a page WordPress made for this user. It doesn't say the user may do the thing, and any signed-in user can get one from a page that prints it. Safe: `check_ajax_referer()` or `wp_verify_nonce()` together with `current_user_can()` on the specific object, such as `current_user_can( 'edit_post', $post_id )`. Look for a handler with a nonce check and no `current_user_can()` before the write.
- `is_admin()` used as a sign-in or permission check. It only says the request is for an admin screen, and it is true for `admin-ajax.php` and `admin-post.php` requests from anyone, signed in or not. Safe: `current_user_can()`. Look for `is_admin()` guarding data or a write.
- A REST route whose `permission_callback` returns true (`'__return_true'`) or a check that doesn't cover the object in the route. A route with no `permission_callback` is also public; WordPress only logs a notice. Safe: a callback that calls `current_user_can()` for the object the route reads or changes. Look at every `register_rest_route()` and read its callback.
- `wp_ajax_nopriv_<action>` and `admin_post_nopriv_<action>` handlers run for signed-out visitors. `wp_ajax_<action>` runs for every signed-in user, subscribers included. Safe: a capability check inside each handler. Look for a write or a private read in a handler that has no `current_user_can()`.
- A handler that calls `update_option()`, `update_user_meta()` or `wp_update_user()` with a name or role from the request. Writing `default_role` and `users_can_register`, or a user's role, makes an admin. Safe: a fixed allowlist of names and a capability check. Look for an option or meta key that comes from `$_POST` or `$_GET`.

## Injection

- `$wpdb` queries with a request value put into the SQL string: `$wpdb->get_results( "... WHERE id = $id" )`. Safe: `$wpdb->prepare()` with `%d`, `%s` or `%f`, and `$wpdb->esc_like()` before a `LIKE` value. Look for a variable inside the string passed to `query()`, `get_results()`, `get_row()`, `get_var()` or `get_col()`.
- A table or column name from the request. `%s` quotes a value, so it can't carry a name. Since WordPress 6.2, `prepare()` takes `%i` for names; on older versions, or for `ORDER BY` direction, use an allowlist. `esc_sql()` adds no quotes, so a value it escaped and then placed unquoted is still injectable. Look for `ORDER BY`, `orderby` and column names from the request.
- Output not escaped for where it lands. `esc_html()` for text, `esc_attr()` inside a quoted attribute, `esc_url()` for `href` and `src` (it drops `javascript:`), `wp_kses()` or `wp_kses_post()` when some HTML is allowed. `sanitize_text_field()` on input is not output escaping, and `esc_attr()` on a URL lets `javascript:` through. Look for `echo` of a variable with no escaping function, or with the wrong one for its place; `_e()` prints and `__()` returns translations unescaped, so prefer `esc_html_e()`.
- `maybe_unserialize()` or `unserialize()` on a cookie, a request field or a remote response. A crafted string builds PHP objects from any loaded class. Setting `allowed_classes` doesn't make it safe; PHP's manual says never to pass untrusted input to `unserialize()`. Safe: `json_decode()`, with `wp_json_encode()` on write. Look for either call on data that didn't come from the database the code wrote itself.

## Sign-in and secrets

- API keys and tokens stored in options and then returned by a handler that reads an option name from the request. Safe: a constant in `wp-config.php` or an environment variable, and handlers that read only fixed option names. Look for `get_option()` with a name from the request.

## Data leaks

- Post meta registered with `show_in_rest => true`. It is returned to anyone who can read the post, which for a published post is everyone. Safe: leave `show_in_rest` off for private meta, or limit the field's schema to the `edit` context, which needs edit rights. `auth_callback` guards writes, not reads. Look at `register_post_meta()`, `register_meta()` and `register_rest_field()` for private values.
- The users endpoint, `/wp-json/wp/v2/users`, lists authors of published posts to anyone, with a slug that is often the login name. Fields added with `register_rest_field()` on users show there too. Safe: a `get_callback` that checks `current_user_can()` for each added field, and, where logins must stay private, removing the users routes for signed-out visitors through the `rest_endpoints` filter. Look for added user fields and for author archives on a site where logins should stay private.
- Private, draft and password-protected posts. `get_post()` returns a post whatever its status, and reading `post_content` skips the password. Safe: check `current_user_can( 'read_post', $id )` and `post_password_required()` before printing. Look for a shortcode, block, feed, REST field or AJAX handler that loads a post by id from the request, or a query with `post_status` set to `any`, `private` or `draft`.

## Web boundary

- `wp_redirect()` with a URL from the request goes to any host. Safe: `wp_safe_redirect()`, which only allows the site's host and the `allowed_redirect_hosts` filter. Either one needs `exit` after it, or the code below still runs. Look for `redirect_to`, `return` or `next` fields and a missing `exit`.
- File uploads that trust the browser's MIME type (`$_FILES[...]['type']`) or the file name's extension, or that write with `move_uploaded_file()` into a web-served folder. Safe: `wp_handle_upload()` or `media_handle_upload()`, which check the type with `wp_check_filetype_and_ext()`. Look for a custom upload path, and for an `upload_mimes` filter that adds `svg` or `html`, which turns an upload into stored XSS.
