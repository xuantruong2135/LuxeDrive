package controller.admin;

import dal.BrandDAO;
import dal.CarDAO;
import dal.ServiceAddonDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Brand;
import model.Car;
import model.ServiceAddon;

public class AdminBrandServiceServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        BrandDAO brandDAO = new BrandDAO();
        ServiceAddonDAO addonDAO = new ServiceAddonDAO();
        CarDAO carDAO = new CarDAO();

        String action = request.getParameter("action");
        if ("deleteBrand".equalsIgnoreCase(action)) {
            try {
                int brandId = Integer.parseInt(request.getParameter("id"));
                if (brandDAO.countCarsByBrandId(brandId) > 0) {
                    response.sendRedirect("admin-brands?error=BrandInUse");
                    return;
                }
                brandDAO.deleteBrand(brandId);
                response.sendRedirect("admin-brands?msg=BrandDeleted");
                return;
            } catch (Exception ignored) {
            }
        } else if ("deleteAddon".equalsIgnoreCase(action)) {
            try {
                int addonId = Integer.parseInt(request.getParameter("id"));
                addonDAO.deleteAddon(addonId);
                response.sendRedirect("admin-brands?msg=AddonDeleted");
                return;
            } catch (Exception ignored) {
            }
        }

        List<Brand> listBrands = brandDAO.getAllBrands();
        List<ServiceAddon> listAddons = addonDAO.getAllAddons();
        List<Car> listCars = carDAO.getAllCars();

        request.setAttribute("listBrands", listBrands);
        request.setAttribute("listAddons", listAddons);
        request.setAttribute("listCars", listCars);
        request.getRequestDispatcher("admin-brands.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        String action = request.getParameter("action");
        BrandDAO brandDAO = new BrandDAO();
        ServiceAddonDAO addonDAO = new ServiceAddonDAO();

        if ("addBrand".equalsIgnoreCase(action)) {
            String name = request.getParameter("name");
            String logoUrl = request.getParameter("logoUrl");
            if (name != null && !name.trim().isEmpty()) {
                brandDAO.addBrand(name.trim(), logoUrl != null ? logoUrl.trim() : "");
                response.sendRedirect("admin-brands?msg=BrandAdded");
                return;
            }
        } else if ("updateBrand".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                String name = request.getParameter("name");
                String logoUrl = request.getParameter("logoUrl");
                brandDAO.updateBrand(id, name.trim(), logoUrl != null ? logoUrl.trim() : "");
                response.sendRedirect("admin-brands?msg=BrandUpdated");
                return;
            } catch (Exception ignored) {
            }
        } else if ("addAddon".equalsIgnoreCase(action)) {
            try {
                String code = request.getParameter("code");
                String name = request.getParameter("name");
                double price = Double.parseDouble(request.getParameter("price"));
                String unit = request.getParameter("unit");
                String description = request.getParameter("description");
                int status = Integer.parseInt(request.getParameter("status"));
                addonDAO.addAddon(code.trim(), name.trim(), price, unit.trim(), description != null ? description.trim() : "", status);
                response.sendRedirect("admin-brands?msg=AddonAdded");
                return;
            } catch (Exception ignored) {
            }
        } else if ("updateAddon".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                String code = request.getParameter("code");
                String name = request.getParameter("name");
                double price = Double.parseDouble(request.getParameter("price"));
                String unit = request.getParameter("unit");
                String description = request.getParameter("description");
                int status = Integer.parseInt(request.getParameter("status"));
                addonDAO.updateAddon(id, code.trim(), name.trim(), price, unit.trim(), description != null ? description.trim() : "", status);
                response.sendRedirect("admin-brands?msg=AddonUpdated");
                return;
            } catch (Exception ignored) {
            }
        }

        response.sendRedirect("admin-brands");
    }

    @Override
    public String getServletInfo() {
        return "AdminBrandServiceServlet - Quan ly hang xe, phan khuc va dich vu di kem";
    }
}
