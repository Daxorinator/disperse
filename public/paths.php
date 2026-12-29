<?php
// Where runtime data lives: uploads, login.json, config.php and caches.
//
// The container sets APP_DATA_DIR to a directory mounted from the host, so the
// code can stay read-only inside the image. Without it, data sits next to the
// code, as upstream ShareX-Custom-Upload expects.
if (!function_exists('data_dir')) {
    function data_dir() {
        $dir = getenv('APP_DATA_DIR');
        return ($dir !== false && $dir !== '') ? rtrim($dir, '/') : getcwd();
    }
}
