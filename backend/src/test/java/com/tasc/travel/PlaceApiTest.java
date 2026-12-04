package com.tasc.travel;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class PlaceApiTest {
    @Autowired
    private MockMvc mockMvc;

    @Test
    void getAllPlaceReturnsDestinationContractWithVietnameseNames() throws Exception {
        mockMvc.perform(get("/api/places/getAllPlace"))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith("application/json"))
                .andExpect(jsonPath("$", hasSize(6)))
                .andExpect(jsonPath("$[0].id").value(1))
                .andExpect(jsonPath("$[0].name").value("Hội An"))
                .andExpect(jsonPath("$[0].imageUrl").value("/images/hoi-an.jpg"))
                .andExpect(jsonPath("$[0].rating").value(4.0));
    }

    @Test
    void destinationImagesAreServedByTheBackend() throws Exception {
        for (String image : new String[]{"hoi-an", "sai-gon", "da-nang", "sa-pa", "ha-long", "da-lat"}) {
            mockMvc.perform(get("/images/" + image + ".jpg"))
                    .andExpect(status().isOk())
                    .andExpect(content().contentTypeCompatibleWith("image/jpeg"));
        }
    }

    @Test
    void flutterWebCanReadApiAndImagesFromLocalDevelopmentOrigin() throws Exception {
        for (String path : new String[]{"/api/places/getAllPlace", "/images/hoi-an.jpg"}) {
            mockMvc.perform(get(path).header("Origin", "http://localhost:8090"))
                    .andExpect(status().isOk())
                    .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:8090"));
        }
    }
}
