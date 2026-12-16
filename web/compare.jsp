<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="lx" uri="/WEB-INF/tlds/luxedrive.tld" %>
<%@ page import="model.Account" %>
<%
    Account currentUser = (Account) session.getAttribute("account");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>So Sánh Thông Số Kỹ Thuật & Giá Thuê Xe – LUXE DRIVE</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .compare-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            background: rgba(18,18,22,0.9);
            border: 1px solid rgba(201,169,110,0.25);
            border-radius: 16px;
            overflow: hidden;
        }
        .compare-table th, .compare-table td {
            padding: 18px 20px;
            border-bottom: 1px solid rgba(255,255,255,0.07);
            border-right: 1px solid rgba(255,255,255,0.06);
            vertical-align: middle;
        }
        .compare-table tr:last-child td, .compare-table tr:last-child th {
            border-bottom: none;
        }
        .compare-table th:first-child, .compare-table td:first-child {
            width: 230px;
            background: rgba(11,11,13,0.85);
            font-weight: 600;
            color: var(--lx-gold);
        }
        .compare-car-img {
            width: 100%;
            height: 180px;
            object-fit: cover;
            border-radius: 12px;
            border: 1px solid rgba(201,169,110,0.3);
            margin-bottom: 12px;
        }
    </style>
</head>
<body>

<nav class="lx-nav is-solid" id="mainNav">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <ul class="navbar-nav flex-row d-none d-lg-flex">
            <li class="nav-item"><a class="nav-link" href="home">Trang chủ</a></li>
            <li class="nav-item"><a class="nav-link" href="cars">Bộ sưu tập</a></li>
            <li class="nav-item"><a class="nav-link active" href="compare">So sánh xe</a></li>
            <li class="nav-item"><a class="nav-link" href="home#services">Dịch vụ</a></li>
        </ul>
        <div class="lx-nav-actions">
            <% if (currentUser == null) { %>
                <a href="login" class="lx-icon-link d-none d-md-inline-flex"><i class="bi bi-person"></i><span>Đăng nhập</span></a>
            <% } else { %>
                <a href="profile" class="lx-icon-link text-gold d-none d-md-inline-flex"><i class="bi bi-person-circle"></i><span><%= currentUser.getFullname() %></span></a>
            <% } %>
            <a href="cars" class="btn-lx btn-lx-gold btn-lx-sm">Bộ sưu tập</a>
        </div>
    </div>
</nav>

<main style="padding-top: 115px;" class="pb-5">
    <div class="container">
        <div class="text-center mb-4">
            <span class="lx-eyebrow center">Công Cụ Đối Chiếu Trực Quan</span>
            <h1 class="lx-title">So sánh <em>Thông số kỹ thuật & Giá thuê</em></h1>
            <p class="text-secondary small">Chọn tối đa 3 mẫu xe sang để đối chiếu trực tiếp mức giá thuê theo ngày, phân khúc, thông số và đánh giá khách hàng.</p>
        </div>

        <!-- Bộ chọn xe để so sánh -->
        <form action="${pageContext.request.contextPath}/compare" method="get" class="lx-panel mb-4">
            <div class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label class="lx-label"><i class="bi bi-1-circle text-gold me-1"></i>Mẫu xe thứ nhất</label>
                    <select name="car1" class="lx-select" onchange="this.form.submit()">
                        <c:forEach items="${allCars}" var="c">
                            <option value="${c.id}" ${car1 != null && car1.id == c.id ? 'selected' : ''}>${c.name} (${c.category})</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="lx-label"><i class="bi bi-2-circle text-gold me-1"></i>Mẫu xe thứ hai</label>
                    <select name="car2" class="lx-select" onchange="this.form.submit()">
                        <c:forEach items="${allCars}" var="c">
                            <option value="${c.id}" ${car2 != null && car2.id == c.id ? 'selected' : ''}>${c.name} (${c.category})</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="lx-label"><i class="bi bi-3-circle text-gold me-1"></i>Mẫu xe thứ ba (Tùy chọn)</label>
                    <select name="car3" class="lx-select" onchange="this.form.submit()">
                        <option value="0">-- Không chọn xe thứ 3 --</option>
                        <c:forEach items="${allCars}" var="c">
                            <option value="${c.id}" ${car3 != null && car3.id == c.id ? 'selected' : ''}>${c.name} (${c.category})</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <button type="submit" class="btn-lx btn-lx-gold w-100">
                        <i class="bi bi-arrow-left-right me-1"></i> Đối Chiếu Ngay
                    </button>
                </div>
            </div>
        </form>

        <!-- Bảng so sánh chi tiết -->
        <div class="table-responsive">
            <table class="compare-table">
                <thead>
                    <tr>
                        <th>Tiêu chí so sánh</th>
                        <c:if test="${car1 != null}">
                            <th class="text-center">
                                <img src="${car1.imageUrl}?v=6" alt="${car1.name}" class="compare-car-img" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                                <div class="lx-car-brand">${car1.brandName}</div>
                                <h5 class="text-white mb-1">${car1.name}</h5>
                            </th>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <th class="text-center">
                                <img src="${car2.imageUrl}?v=6" alt="${car2.name}" class="compare-car-img" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                                <div class="lx-car-brand">${car2.brandName}</div>
                                <h5 class="text-white mb-1">${car2.name}</h5>
                            </th>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <th class="text-center">
                                <img src="${car3.imageUrl}?v=6" alt="${car3.name}" class="compare-car-img" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                                <div class="lx-car-brand">${car3.brandName}</div>
                                <h5 class="text-white mb-1">${car3.name}</h5>
                            </th>
                        </c:if>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><i class="bi bi-cash-stack me-2"></i>Giá thuê theo ngày</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center"><strong class="fs-5 text-gold"><lx:price amount="${car1.pricePerDay}"/></strong> <span class="small text-secondary">/ngày</span></td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center"><strong class="fs-5 text-gold"><lx:price amount="${car2.pricePerDay}"/></strong> <span class="small text-secondary">/ngày</span></td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center"><strong class="fs-5 text-gold"><lx:price amount="${car3.pricePerDay}"/></strong> <span class="small text-secondary">/ngày</span></td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-calendar3 me-2"></i>Gói thuê 3 ngày</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center text-white"><lx:price amount="${car1.pricePerDay * 3}"/></td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center text-white"><lx:price amount="${car2.pricePerDay * 3}"/></td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center text-white"><lx:price amount="${car3.pricePerDay * 3}"/></td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-shield-lock me-2"></i>Mức đặt cọc (30%)</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center text-warning fw-semibold"><lx:price amount="${car1.pricePerDay * 0.3}"/> / ngày</td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center text-warning fw-semibold"><lx:price amount="${car2.pricePerDay * 0.3}"/> / ngày</td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center text-warning fw-semibold"><lx:price amount="${car3.pricePerDay * 0.3}"/> / ngày</td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-award me-2"></i>Hãng sản xuất</td>
                        <c:if test="${car1 != null}"><td class="text-center text-white fw-semibold">${car1.brandName}</td></c:if>
                        <c:if test="${car2 != null}"><td class="text-center text-white fw-semibold">${car2.brandName}</td></c:if>
                        <c:if test="${car3 != null}"><td class="text-center text-white fw-semibold">${car3.brandName}</td></c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-car-front me-2"></i>Phân khúc kiểu dáng</td>
                        <c:if test="${car1 != null}"><td class="text-center"><span class="badge bg-dark border border-secondary px-3 py-2">${car1.category}</span></td></c:if>
                        <c:if test="${car2 != null}"><td class="text-center"><span class="badge bg-dark border border-secondary px-3 py-2">${car2.category}</span></td></c:if>
                        <c:if test="${car3 != null}"><td class="text-center"><span class="badge bg-dark border border-secondary px-3 py-2">${car3.category}</span></td></c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-gear-wide-connected me-2"></i>Động cơ & Hộp số</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center small text-white">${car1.engine} · ${car1.transmission}</td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center small text-white">${car2.engine} · ${car2.transmission}</td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center small text-white">${car3.engine} · ${car3.transmission}</td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-people me-2"></i>Số chỗ & Nhiên liệu</td>
                        <c:if test="${car1 != null}"><td class="text-center small text-white">${car1.seats} chỗ ngồi · ${car1.fuelType}</td></c:if>
                        <c:if test="${car2 != null}"><td class="text-center small text-white">${car2.seats} chỗ ngồi · ${car2.fuelType}</td></c:if>
                        <c:if test="${car3 != null}"><td class="text-center small text-white">${car3.seats} chỗ ngồi · ${car3.fuelType}</td></c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-star-fill me-2"></i>Đánh giá khách hàng</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center">
                                <span class="text-gold fw-bold">★ ${rating1}/5.0</span>
                                <span class="small text-secondary d-block">(${reviewCount1} lượt đánh giá)</span>
                            </td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center">
                                <span class="text-gold fw-bold">★ ${rating2}/5.0</span>
                                <span class="small text-secondary d-block">(${reviewCount2} lượt đánh giá)</span>
                            </td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center">
                                <span class="text-gold fw-bold">★ ${rating3}/5.0</span>
                                <span class="small text-secondary d-block">(${reviewCount3} lượt đánh giá)</span>
                            </td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-check2-circle me-2"></i>Tình trạng xe hiện tại</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${car1.status == 1}"><span class="lx-badge lx-badge-completed">Sẵn sàng cho thuê</span></c:when>
                                    <c:when test="${car1.status == 2}"><span class="lx-badge lx-badge-renting">Đang được thuê</span></c:when>
                                    <c:otherwise><span class="lx-badge lx-badge-pending">Đang bảo dưỡng</span></c:otherwise>
                                </c:choose>
                            </td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${car2.status == 1}"><span class="lx-badge lx-badge-completed">Sẵn sàng cho thuê</span></c:when>
                                    <c:when test="${car2.status == 2}"><span class="lx-badge lx-badge-renting">Đang được thuê</span></c:when>
                                    <c:otherwise><span class="lx-badge lx-badge-pending">Đang bảo dưỡng</span></c:otherwise>
                                </c:choose>
                            </td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${car3.status == 1}"><span class="lx-badge lx-badge-completed">Sẵn sàng cho thuê</span></c:when>
                                    <c:when test="${car3.status == 2}"><span class="lx-badge lx-badge-renting">Đang được thuê</span></c:when>
                                    <c:otherwise><span class="lx-badge lx-badge-pending">Đang bảo dưỡng</span></c:otherwise>
                                </c:choose>
                            </td>
                        </c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-card-text me-2"></i>Đặc điểm nổi bật</td>
                        <c:if test="${car1 != null}"><td class="small text-secondary">${car1.description}</td></c:if>
                        <c:if test="${car2 != null}"><td class="small text-secondary">${car2.description}</td></c:if>
                        <c:if test="${car3 != null}"><td class="small text-secondary">${car3.description}</td></c:if>
                    </tr>
                    <tr>
                        <td><i class="bi bi-lightning-charge me-2"></i>Lựa chọn đặt xe</td>
                        <c:if test="${car1 != null}">
                            <td class="text-center">
                                <div class="d-flex justify-content-center gap-2 flex-wrap">
                                    <a href="car-detail?id=${car1.id}" class="btn-lx btn-lx-outline btn-lx-sm">Chi tiết</a>
                                    <c:if test="${car1.status == 1}">
                                        <a href="booking?id=${car1.id}" class="btn-lx btn-lx-gold btn-lx-sm">Đặt xe ngay</a>
                                    </c:if>
                                </div>
                            </td>
                        </c:if>
                        <c:if test="${car2 != null}">
                            <td class="text-center">
                                <div class="d-flex justify-content-center gap-2 flex-wrap">
                                    <a href="car-detail?id=${car2.id}" class="btn-lx btn-lx-outline btn-lx-sm">Chi tiết</a>
                                    <c:if test="${car2.status == 1}">
                                        <a href="booking?id=${car2.id}" class="btn-lx btn-lx-gold btn-lx-sm">Đặt xe ngay</a>
                                    </c:if>
                                </div>
                            </td>
                        </c:if>
                        <c:if test="${car3 != null}">
                            <td class="text-center">
                                <div class="d-flex justify-content-center gap-2 flex-wrap">
                                    <a href="car-detail?id=${car3.id}" class="btn-lx btn-lx-outline btn-lx-sm">Chi tiết</a>
                                    <c:if test="${car3.status == 1}">
                                        <a href="booking?id=${car3.id}" class="btn-lx btn-lx-gold btn-lx-sm">Đặt xe ngay</a>
                                    </c:if>
                                </div>
                            </td>
                        </c:if>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
