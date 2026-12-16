package filter;

import java.io.IOException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;

/**
 * AuthFilter - Phân quyền truy cập toàn hệ thống LuxeDrive
 *
 * PHÂN QUYỀN:
 *   Role 1 = ADMIN    -> /admin-cars, /admin-dashboard, /admin-*
 *   Role 2 = STAFF    -> /staff-dashboard, /staff-*
 *   Role 3 = CUSTOMER -> /booking, /my-bookings, /profile
 *   Chưa đăng nhập   -> Chỉ được vào public pages
 */
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest servletRequest, ServletResponse servletResponse, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest)  servletRequest;
        HttpServletResponse response = (HttpServletResponse) servletResponse;

        String path = request.getServletPath();

        // =====================================================================
        // 1. PUBLIC PATHS - Không cần đăng nhập, cho qua ngay
        // =====================================================================
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        // =====================================================================
        // 2. Lấy thông tin session
        // =====================================================================
        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;

        // =====================================================================
        // 3. Chưa đăng nhập
        // =====================================================================
        if (account == null) {
            if (path.equals("/booking") || path.equals("/booking.jsp")) {
                if (session == null) session = request.getSession(true);
                String queryStr = request.getQueryString();
                session.setAttribute("redirectAfterLogin",
                        "booking" + (queryStr != null ? "?" + queryStr : ""));
                response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            } else {
                response.sendRedirect(request.getContextPath() + "/login");
            }
            return;
        }

        // =====================================================================
        // 4. ADMIN paths - Chỉ role=1 được vào
        // =====================================================================
        if (path.startsWith("/admin")) {
            if (account.getRole() == 1) {
                chain.doFilter(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/login?error=AccessDenied");
            }
            return;
        }

        // =====================================================================
        // 5. STAFF paths - role=1 hoặc role=2
        // =====================================================================
        if (path.startsWith("/staff")) {
            if (account.getRole() == 1 || account.getRole() == 2) {
                chain.doFilter(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
            return;
        }

        // =====================================================================
        // 6. Các trang còn lại: đã đăng nhập -> cho qua
        // =====================================================================
        chain.doFilter(request, response);
    }

    private boolean isPublicPath(String path) {
        // Trang xác thực
        if (path.equals("/login") || path.equals("/login.jsp"))           return true;
        if (path.equals("/register") || path.equals("/register.jsp"))     return true;
        if (path.equals("/logout"))                                       return true;
        if (path.equals("/forgot-password") || path.equals("/forgot-password.jsp")) return true;
        if (path.equals("/google-auth"))                                  return true;
        if (path.equals("/google-login"))                                 return true;

        // Trang public người dùng
        if (path.equals("/home") || path.equals("/home.jsp"))             return true;
        if (path.equals("/cars") || path.equals("/cars.jsp"))             return true;
        if (path.equals("/car-detail") || path.equals("/car-detail.jsp")) return true;
        if (path.equals("/compare") || path.equals("/compare.jsp"))       return true;

        // Trang gốc
        if (path.equals("/") || path.isEmpty() || path.equals("/index.jsp")) return true;

        // Static resources
        if (path.startsWith("/assets/"))    return true;
        if (path.startsWith("/css/"))       return true;
        if (path.startsWith("/js/"))        return true;
        if (path.endsWith(".css"))          return true;
        if (path.endsWith(".js"))           return true;
        if (path.endsWith(".jpg"))          return true;
        if (path.endsWith(".jpeg"))         return true;
        if (path.endsWith(".png"))          return true;
        if (path.endsWith(".gif"))          return true;
        if (path.endsWith(".ico"))          return true;
        if (path.endsWith(".svg"))          return true;
        if (path.endsWith(".woff"))         return true;
        if (path.endsWith(".woff2"))        return true;
        if (path.endsWith(".ttf"))          return true;
        if (path.endsWith(".map"))          return true;

        return false;
    }

    @Override
    public void destroy() {}
}