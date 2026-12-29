package com.otel.service;

import com.otel.repository.KonaklamaRepository;
import java.math.BigDecimal;
import java.util.Map;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@PreAuthorize("hasAnyRole('ADMIN', 'RESEPSIYONIST')")
public class CheckoutService {
    private final KonaklamaRepository repository;

    public CheckoutService(KonaklamaRepository repository) {
        this.repository = repository;
    }

    // İki okuma aynı anlık görüntüyü paylaşır.
    @Transactional(readOnly = true)
    public Map<String,Object> hesap(int id) {
        return repository.hesap(id);
    }

    // Bakiyeyi ve ödeme türünü SQL prosedürü kilit altında denetler.
    // COMMIT ve ROLLBACK sahibi prosedür olduğu için burada ikinci bir işlem açılmaz.
    public void checkoutYap(int id, BigDecimal tutar, String tur) {
        if (tutar == null || tutar.scale() > 2 || tutar.abs().compareTo(new BigDecimal("99999999.99")) > 0)
            throw new IllegalArgumentException("Tutar en fazla sekiz tam ve iki ondalık basamak içermeli.");
        if (tur == null || tur.length() > 40) throw new IllegalArgumentException("Ödeme türünü kontrol edin.");
        repository.cikis(id, tutar, tur);
    }
}
