
package com.agrimark.api.controller;

import com.agrimark.api.entity.Crop;
import com.agrimark.api.repository.CropRepository;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/crops")
@CrossOrigin(origins = "*")
public class CropController {

    private final CropRepository cropRepository;

    public CropController(CropRepository cropRepository) {
        this.cropRepository = cropRepository;
    }

    // Add a new crop
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Crop addCrop(@Valid @RequestBody Crop crop) {
        return cropRepository.save(crop);
    }

    // Get all crops
    @GetMapping
    public List<Crop> getAllCrops() {
        return cropRepository.findAll();
    }

    // Get crop by ID
    @GetMapping("/{id}")
    public Crop getCropById(@PathVariable Long id) {
        return cropRepository.findById(id)
                .orElseThrow(() ->
                        new RuntimeException("Crop not found with ID: " + id));
    }
}
