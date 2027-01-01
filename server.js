#!/usr/bin/env node
// Máy chủ nhỏ để chạy game trên máy của bạn cho cả công ty (cùng mạng nội bộ) truy cập.
// Không cần cài thêm gì ngoài Node.js. Chạy:  node server.js   (hoặc  node server.js 7101)
//
// An toàn: chỉ phục vụ đúng các file trong danh sách ALLOWED bên dưới, không cho
// đọc file nào khác trên máy (chặn kiểu tấn công ../../ ra ngoài thư mục).

'use strict';

const http = require('http');
const fs = require('fs');
const os = require('os');
const path = require('path');

const PORT = Number(process.argv[2] || process.env.PORT || 7101);
const HOST = process.env.HOST || '0.0.0.0'; // 0.0.0.0 = cho máy khác trong mạng truy cập

// Đường dẫn trên web -> file thật + kiểu nội dung. Muốn thêm file (ảnh, nhạc...) thì thêm vào đây.
const ALLOWED = {
  '/': { file: 'index.html', type: 'text/html; charset=utf-8' },
  '/index.html': { file: 'index.html', type: 'text/html; charset=utf-8' },
  '/favicon.svg': { file: 'favicon.svg', type: 'image/svg+xml' },
  '/favicon.ico': { file: 'favicon.ico', type: 'image/x-icon' },
  '/apple-touch-icon.png': { file: 'apple-touch-icon.png', type: 'image/png' },
};

const SECURITY_HEADERS = {
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'no-referrer',
  'X-Frame-Options': 'SAMEORIGIN',
  'X-Dua-Ngua': '1', // để script cài đặt nhận ra đúng server game
};

const server = http.createServer((req, res) => {
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.writeHead(405, { Allow: 'GET, HEAD', ...SECURITY_HEADERS });
    return res.end();
  }

  const urlPath = new URL(req.url, 'http://localhost').pathname;
  const entry = ALLOWED[urlPath];
  if (!entry) {
    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8', ...SECURITY_HEADERS });
    return res.end('Không tìm thấy trang');
  }

  // Đọc mỗi lần để sửa index.html xong chỉ cần tải lại trang, không phải khởi động lại server.
  fs.readFile(path.join(__dirname, entry.file), (err, data) => {
    if (err) {
      res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8', ...SECURITY_HEADERS });
      return res.end('Lỗi đọc file');
    }
    res.writeHead(200, {
      'Content-Type': entry.type,
      'Content-Length': data.length,
      'Cache-Control': 'no-cache',
      ...SECURITY_HEADERS,
    });
    res.end(req.method === 'HEAD' ? undefined : data);
  });

  console.log(`${new Date().toLocaleTimeString()}  ${req.socket.remoteAddress}  ${req.method} ${urlPath}`);
});

// Liệt kê các địa chỉ IPv4 nội bộ của máy để gửi cho đồng nghiệp.
function lanAddresses() {
  const out = [];
  for (const [name, list] of Object.entries(os.networkInterfaces())) {
    for (const a of list || []) {
      if (a.family === 'IPv4' && !a.internal) out.push({ name, address: a.address });
    }
  }
  return out;
}

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error(`Cổng ${PORT} đang bị chương trình khác dùng. Thử: node server.js 8081`);
  } else {
    console.error(err);
  }
  process.exit(1);
});

server.listen(PORT, HOST, () => {
  console.log('\n🏇  Đua Ngựa Định Mệnh đang chạy!\n');
  console.log(`   Trên máy này:   http://localhost:${PORT}`);
  const ips = lanAddresses();
  if (ips.length) {
    console.log('   Gửi cho mọi người trong công ty (cùng mạng):');
    for (const { name, address } of ips) console.log(`     http://${address}:${PORT}   (${name})`);
  } else {
    console.log('   Không thấy địa chỉ mạng nội bộ nào. Máy đã kết nối mạng chưa?');
  }
  console.log('\n   Nhấn Ctrl+C để tắt.\n');
});
