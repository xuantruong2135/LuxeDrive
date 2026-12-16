package controller.user;

import dal.BrandDAO;
import dal.CarDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Brand;
import model.Car;

public class HomeServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        CarDAO carDAO = new CarDAO();
        BrandDAO brandDAO = new BrandDAO();

        List<Car> listCars = carDAO.getAllCars();
        List<Brand> listBrands = brandDAO.getAllBrands();

        request.setAttribute("listCars", listCars);
        request.setAttribute("listBrands", listBrands);
        request.getRequestDispatcher("index.jsp").forward(request, response);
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
        return "HomeServlet - Trang chu LuxeDrive";
    }
}
