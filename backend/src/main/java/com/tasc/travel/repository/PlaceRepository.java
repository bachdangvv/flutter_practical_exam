package com.tasc.travel.repository;

import com.tasc.travel.model.Place;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class PlaceRepository {
    private final List<Place> places = List.of(
            new Place(1, "Hội An", "/images/hoi-an.jpg", 4.0),
            new Place(2, "Sài Gòn", "/images/sai-gon.jpg", 4.5),
            new Place(3, "Đà Nẵng", "/images/da-nang.jpg", 4.7),
            new Place(4, "Sa Pa", "/images/sa-pa.jpg", 4.8),
            new Place(5, "Hạ Long", "/images/ha-long.jpg", 4.9),
            new Place(6, "Đà Lạt", "/images/da-lat.jpg", 4.6)
    );

    public List<Place> findAll() {
        return places;
    }
}
