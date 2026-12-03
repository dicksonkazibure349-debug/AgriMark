package com.agrimark.api.controller;

import com.agrimark.api.entity.Crop;
import com.agrimark.api.service.CropService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/crops")
@CrossOrigin(origins = "*")
public class CropController {

    private final CropService cropService;

    public CropController(CropService cropService) {
        this.cropService = cropService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Crop addCrop(@Valid @RequestBody Crop crop) {
        return cropService.addCrop(crop);
    }

    @GetMapping("/search")
    public List<Crop> searchCrops(@RequestParam String keyword) {
        return cropService.searchCrops(keyword);
    }

    @GetMapping
    public List<Crop> getAllCrops() {
        return cropService.getAllCrops();
    }

    @GetMapping("/{id}")
    public Crop getCropById(@PathVariable Long id) {
        return cropService.getCropById(id);
    }

    @PutMapping("/{id}")
    public Crop updateCrop(
            @PathVariable Long id,
            @Valid @RequestBody Crop updatedCrop) {
        return cropService.updateCrop(id, updatedCrop);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteCrop(@PathVariable Long id) {
        cropService.deleteCrop(id);
    }
}
