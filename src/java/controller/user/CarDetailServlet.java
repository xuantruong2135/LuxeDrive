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
import model.Review;

public class CarDetailServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        String idRaw = request.getParameter("id");
        int carId = 1;
        try {
            if (idRaw != null && !idRaw.trim().isEmpty()) {
                carId = Integer.parseInt(idRaw.trim());
            }
        } catch (Exception ignored) {
        }

        CarDAO carDAO = new CarDAO();
        Car car = carDAO.getCarById(carId);

        if (car == null) {
            List<Car> list = carDAO.getAllCars();
            if (list != null && !list.isEmpty()) {
                car = list.get(0);
            }
        }

        int finalCarId = (car != null) ? car.getId() : carId;
        List<Car> relatedCars = carDAO.getRelatedCars(finalCarId, 3);

        // Nạp danh sách đánh giá & điểm trung bình (Chức năng #14)
        ReviewDAO reviewDAO = new ReviewDAO();
        List<Review> reviews = reviewDAO.getReviewsByCarId(finalCarId);
        double avgRating = reviewDAO.getAverageRating(finalCarId);
        int reviewCount = reviewDAO.countReviewsByCarId(finalCarId);

        request.setAttribute("car", car);
        request.setAttribute("relatedCars", relatedCars);
        request.setAttribute("reviews", reviews);
        request.setAttribute("avgRating", avgRating);
        request.setAttribute("reviewCount", reviewCount);
        request.getRequestDispatcher("car-detail.jsp").forward(request, response);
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
        return "CarDetailServlet - Chi tiet xe hang sang va danh gia khach hang";
    }
}
