# Shared proxy settings for the Rails container (included by nginx.conf)
proxy_http_version 1.1;
# Keep the browser's Host (with port) so Rails' origin check and host authorization see the page's origin
proxy_set_header Host $http_host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
proxy_set_header X-Forwarded-Host $http_host;

# Stream uploads straight to Rails, and never write (decrypted) downloads to nginx temp files
proxy_request_buffering off;
proxy_max_temp_file_size 0;

proxy_connect_timeout 10s;
proxy_send_timeout 600s;
proxy_read_timeout 600s;
