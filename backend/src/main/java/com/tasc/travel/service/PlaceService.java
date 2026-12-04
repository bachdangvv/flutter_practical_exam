package com.tasc.travel.service;

import com.tasc.travel.model.Place;
import com.tasc.travel.repository.PlaceRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PlaceService {
    private final PlaceRepository placeRepository;

    public PlaceService(PlaceRepository placeRepository) {
        this.placeRepository = placeRepository;
    }

    public List<Place> getAllPlace() {
        return placeRepository.findAll();
    }
}
