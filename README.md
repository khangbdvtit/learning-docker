# Dự án 2: Docker Compose — Angular + Spring Boot + PostgreSQL

## Cấu trúc (đặt vào thư mục gốc project Angular `learning-docker`)
    learning-docker/
    ├── backend/                 <- THƯ MỤC MỚI (Spring Boot)
    │   ├── Dockerfile
    │   ├── .dockerignore
    │   ├── pom.xml
    │   └── src/...
    ├── docker-compose.yml       <- MỚI
    ├── .env.example             <- MỚI (copy thành .env)
    ├── nginx.conf               <- THAY file cũ (thêm proxy /api)
    ├── Dockerfile               <- giữ nguyên từ Dự án 1
    └── src/ ... (Angular)

## Chạy
    copy .env.example .env        (Windows)   |  cp .env.example .env (Mac/Linux)
    docker compose up -d --build
    docker compose ps             # db và api phải healthy
    docker compose logs -f api

## Kiểm tra
    curl http://localhost:8080/actuator/health
    curl -X POST http://localhost:8080/api/notes -H "Content-Type: application/json" -d "{\"content\":\"hello docker\"}"
    curl http://localhost:8080/api/notes
    curl http://localhost:4200/api/notes     # đi qua nginx -> api (chứng minh proxy hoạt động)

## Kiểm tra dữ liệu có được giữ lại không
    docker compose down            # xóa container, GIỮ volume
    docker compose up -d
    curl http://localhost:8080/api/notes     # note cũ vẫn còn
    docker compose down -v         # xóa cả volume -> mất dữ liệu

## Checklist hoàn thành
- [ ] `docker compose ps` hiện db và api ở trạng thái healthy
- [ ] POST rồi GET /api/notes trả về dữ liệu vừa tạo
- [ ] `curl localhost:4200/api/notes` hoạt động (qua nginx)
- [ ] `down` rồi `up` lại: dữ liệu vẫn còn; `down -v`: dữ liệu mất
- [ ] File `.env` KHÔNG được commit (thêm vào .gitignore)

## Thử thách
1. Tắt db (`docker compose stop db`), xem log của api báo gì? Bật lại thì sao?
2. Bỏ `condition: service_healthy`, chạy `up` từ trạng thái sạch. Quan sát api có lỗi kết nối db không.
3. Mở cổng 5432 và kết nối DBeaver/pgAdmin để xem bảng `note`.
4. Đổi `POSTGRES_PASSWORD` trong `.env` mà không xóa volume. Điều gì xảy ra? Vì sao?
5. Dùng `docker compose exec db psql -U app -d appdb` rồi chạy `SELECT * FROM note;`

-----------------------------------------------------------------------------------------------------------

# Dự án 3: CI với GitHub Actions

## Cài đặt
1. Copy thư mục `.github/` vào thư mục gốc project (cùng cấp `package.json`).
2. Đảm bảo `.env` nằm trong `.gitignore` (KHÔNG đẩy mật khẩu lên GitHub).
3. Tạo repo mới trên github.com (để trống, không thêm README).
4. Đẩy code lên:

       git add .
       git commit -m "Add CI workflow"
       git branch -M main
       git remote add origin https://github.com/<user>/learning-docker.git
       git push -u origin main

   (Nếu branch của bạn là `master` và muốn giữ nguyên, bỏ lệnh `git branch -M main`
   và push `master`; workflow đã nghe cả `main` lẫn `master`.)
5. Mở tab **Actions** của repo để xem pipeline chạy.

## Pipeline làm gì
    push / pull_request
        ├── frontend  : npm ci -> test -> build Angular
        ├── backend   : mvn verify (Java 21)
        └── compose-config : validate docker-compose.yml
              (frontend + backend pass)
                    └── docker (matrix web, api): build image, có cache

## Checklist hoàn thành
- [ ] Lần chạy đầu tiên xong, có dấu tick xanh ở tab Actions
- [ ] Lần chạy thứ hai nhanh hơn (cache npm, Maven, Docker layer)
- [ ] Cố tình làm hỏng 1 test -> pipeline đỏ, job `docker` KHÔNG chạy
- [ ] Mở Pull Request: CI tự chạy và hiện trạng thái ngay trong PR
- [ ] Thêm badge CI vào README của repo

## Thử thách
1. Làm hỏng test Angular (vd sửa expect trong app.spec.ts), push và đọc log lỗi.
2. So sánh thời gian lần chạy 1 và lần chạy 2 của job `docker` (cache gha).
3. Thêm matrix `node-version: [22, 24]` cho job `frontend`.
4. Bật branch protection: không merge vào main nếu CI chưa xanh.
5. Thêm bước `docker compose up -d` + `curl` health check để test end-to-end.
