package controller.user;

import dal.BrandDAO;
import dal.CarDAO;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Brand;
import model.Car;

public class CarListServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String keyword = request.getParameter("keyword");
        String[] brandParams = request.getParameterValues("brand");
        String category = request.getParameter("category");
        String maxPriceRaw = request.getParameter("maxPrice");
        String availableRaw = request.getParameter("available");
        String sort = request.getParameter("sort");

        List<Integer> selectedBrands = new ArrayList<>();
        if (brandParams != null) {
            for (String b : brandParams) {
                try {
                    int id = Integer.parseInt(b.trim());
                    if (id > 0) {
                        selectedBrands.add(id);
                    }
                } catch (Exception ignored) {
                }
            }
        }

        // Chuyển đổi các giá trị category từ thanh tìm kiếm trang chủ (nếu có)
        if (category != null) {
            category = category.trim();
            if (category.contains("Sedan")) {
                category = "Sedan";
            } else if (category.contains("SUV")) {
                category = "SUV";
            } else if (category.contains("thể thao") || category.contains("Thể thao") || category.contains("Supercar")) {
                category = "Supercar";
            } else if (category.contains("Coupe")) {
                category = "Coupe";
            } else if (category.contains("Mui trần") || category.contains("Convertible")) {
                category = "Convertible";
            } else if (category.contains("Tất cả")) {
                category = "";
            }
        }

        Double maxPrice = null;
        try {
            if (maxPriceRaw != null && !maxPriceRaw.trim().isEmpty()) {
                maxPrice = Double.parseDouble(maxPriceRaw.trim());
            }
        } catch (Exception ignored) {
        }

        boolean onlyAvailable = "on".equalsIgnoreCase(availableRaw) || "1".equals(availableRaw) || "true".equalsIgnoreCase(availableRaw);

        CarDAO carDAO = new CarDAO();
        BrandDAO brandDAO = new BrandDAO();

        List<Car> listCars = carDAO.filterCarsForCustomer(keyword, selectedBrands, category, maxPrice, onlyAvailable, sort);
        List<Brand> listBrands = brandDAO.getAllBrands();
        int totalAllCars = carDAO.countTotalCars();

        request.setAttribute("listCars", listCars);
        request.setAttribute("listBrands", listBrands);
        request.setAttribute("totalAllCars", totalAllCars);

        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("selectedBrands", selectedBrands);
        request.setAttribute("selectedCategory", category != null ? category : "");
        request.setAttribute("selectedMaxPrice", maxPrice != null ? maxPrice.longValue() : 50000000L);
        request.setAttribute("onlyAvailable", onlyAvailable);
        request.setAttribute("selectedSort", sort != null ? sort : "");

        request.getRequestDispatcher("cars.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "CarListServlet - Danh sach va bo loc xe cho thue";
    }
}
