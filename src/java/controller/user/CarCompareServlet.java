package controller.user;

import dal.CarDAO;
import dal.ReviewDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Car;

public class CarCompareServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        CarDAO carDAO = new CarDAO();
        ReviewDAO reviewDAO = new ReviewDAO();
        List<Car> allCars = carDAO.getAllCars();

        int id1 = 0;
        int id2 = 0;
        int id3 = 0;

        try {
            String p1 = request.getParameter("car1");
            if (p1 != null && !p1.trim().isEmpty()) {
                id1 = Integer.parseInt(p1.trim());
            }
        } catch (NumberFormatException ignored) {
        }

        try {
            String p2 = request.getParameter("car2");
            if (p2 != null && !p2.trim().isEmpty()) {
                id2 = Integer.parseInt(p2.trim());
            }
        } catch (NumberFormatException ignored) {
        }

        try {
            String p3 = request.getParameter("car3");
            if (p3 != null && !p3.trim().isEmpty()) {
                id3 = Integer.parseInt(p3.trim());
            }
        } catch (NumberFormatException ignored) {
        }

        // Mặc định chọn 2 mẫu xe đầu tiên nếu người dùng chưa chọn
        if (id1 == 0 && allCars != null && !allCars.isEmpty()) {
            id1 = allCars.get(0).getId();
        }
        if (id2 == 0 && allCars != null && allCars.size() >= 2) {
            for (Car c : allCars) {
                if (c.getId() != id1) {
                    id2 = c.getId();
                    break;
                }
            }
        }

        Car car1 = (id1 > 0) ? carDAO.getCarById(id1) : null;
        Car car2 = (id2 > 0) ? carDAO.getCarById(id2) : null;
        Car car3 = (id3 > 0) ? carDAO.getCarById(id3) : null;

        if (car1 != null) {
            request.setAttribute("car1", car1);
            request.setAttribute("rating1", reviewDAO.getAverageRating(car1.getId()));
            request.setAttribute("reviewCount1", reviewDAO.countReviewsByCarId(car1.getId()));
        }
        if (car2 != null) {
            request.setAttribute("car2", car2);
            request.setAttribute("rating2", reviewDAO.getAverageRating(car2.getId()));
            request.setAttribute("reviewCount2", reviewDAO.countReviewsByCarId(car2.getId()));
        }
        if (car3 != null) {
            request.setAttribute("car3", car3);
            request.setAttribute("rating3", reviewDAO.getAverageRating(car3.getId()));
            request.setAttribute("reviewCount3", reviewDAO.countReviewsByCarId(car3.getId()));
        }

        request.setAttribute("allCars", allCars);
        request.getRequestDispatcher("compare.jsp").forward(request, response);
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
        return "CarCompareServlet - So sanh thong so ky thuat va gia thue giua cac xe";
    }
}
