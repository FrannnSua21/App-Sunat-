<?php
require_once('api_signature/XMLSecurityKey.php');
require_once('api_signature/XMLSecurityDSig.php');
require_once('api_signature/XMLSecEnc.php');

class Signature {
    public function signature_xml($flg_firma, $ruta, $ruta_firma, $pass_firma) {        
        $doc = new DOMDocument();

        $doc->formatOutput = FALSE;
        $doc->preserveWhiteSpace = TRUE;
        $doc->load($ruta);

        $objDSig = new XMLSecurityDSig(FALSE);
        $objDSig->setCanonicalMethod(XMLSecurityDSig::C14N);
        $options['force_uri'] = TRUE;
        $options['id_name'] = 'ID';
        $options['overwrite'] = FALSE;

        $objDSig->addReference($doc, XMLSecurityDSig::SHA1, array('http://www.w3.org/2000/09/xmldsig#enveloped-signature'), $options);
        $objKey = new XMLSecurityKey(XMLSecurityKey::RSA_SHA1, array('type' => 'private'));

        $privateKey = null;
        $certificate = null;

        if (file_exists($ruta_firma)) {
            $pfx = file_get_contents($ruta_firma);
            $key = array();

            if (openssl_pkcs12_read($pfx, $key, $pass_firma) && ! empty($key['pkey']) && ! empty($key['cert'])) {
                $privateKey = $key['pkey'];
                $certificate = $key['cert'];
            }

            if (empty($privateKey) || empty($certificate)) {
                $pemFiles = $this->loadPemFiles($ruta_firma);
                if (! empty($pemFiles['pkey']) && ! empty($pemFiles['cert'])) {
                    $privateKey = $pemFiles['pkey'];
                    $certificate = $pemFiles['cert'];
                }
            }

            if ((empty($privateKey) || empty($certificate)) && function_exists('shell_exec')) {
                $parsed = $this->extractPfxPem($ruta_firma, $pass_firma);
                if (! empty($parsed['pkey']) && ! empty($parsed['cert'])) {
                    $privateKey = $parsed['pkey'];
                    $certificate = $parsed['cert'];

                    $pemFiles = $this->loadPemPaths($ruta_firma);
                    if (! empty($pemFiles['keyPath']) && ! empty($pemFiles['certPath'])) {
                        @file_put_contents($pemFiles['keyPath'], $privateKey);
                        @file_put_contents($pemFiles['certPath'], $certificate);
                    }
                }
            }
        }

        if (empty($privateKey) || empty($certificate)) {
            throw new Exception('No se pudo cargar la llave o el certificado digital. Verifique la ruta y contraseña del archivo PFX.');
        }

        $objKey->loadKey($privateKey);
        $objDSig->add509Cert($certificate, TRUE, FALSE);
        $objDSig->sign($objKey, $doc->documentElement->getElementsByTagName("ExtensionContent")->item($flg_firma));

        $atributo = $doc->getElementsByTagName('Signature')->item(0);
        $atributo->setAttribute('Id', 'SignatureSP');
        
        //===================rescatamos Codigo(HASH_CPE)==================
        $hash_cpe = $doc->getElementsByTagName('DigestValue')->item(0)->nodeValue;
        $firma_cpe = $doc->getElementsByTagName('SignatureValue')->item(0)->nodeValue;

        $doc->save($ruta);
        $resp['respuesta'] = 'ok';
        $resp['hash_cpe'] = $hash_cpe;
        $resp['firma_cpe'] = $firma_cpe;
        return $resp;
    }

    private function extractPfxPem($ruta_firma, $pass_firma) {
        $result = array('pkey' => null, 'cert' => null);

        if (! function_exists('shell_exec')) {
            return $result;
        }

        $ruta_firma_escaped = str_replace('"', '\\"', $ruta_firma);
        $pass_firma_escaped = str_replace('"', '\\"', $pass_firma);
        $command = sprintf('openssl pkcs12 -in "%s" -nodes -passin pass:%s -legacy 2>&1', $ruta_firma_escaped, $pass_firma_escaped);
        $output = shell_exec($command);
        if (empty($output)) {
            return $result;
        }

        if (preg_match('/-----BEGIN PRIVATE KEY-----(.*?)-----END PRIVATE KEY-----/s', $output, $keyMatch)) {
            $result['pkey'] = trim($keyMatch[0]);
        }
        if (preg_match('/-----BEGIN CERTIFICATE-----(.*?)-----END CERTIFICATE-----/s', $output, $certMatch)) {
            $result['cert'] = trim($certMatch[0]);
        }

        return $result;
    }

    private function loadPemFiles($ruta_firma) {
        $paths = $this->loadPemPaths($ruta_firma);
        $result = array('pkey' => null, 'cert' => null);

        if (! empty($paths['keyPath']) && file_exists($paths['keyPath'])) {
            $result['pkey'] = file_get_contents($paths['keyPath']);
        }
        if (! empty($paths['certPath']) && file_exists($paths['certPath'])) {
            $result['cert'] = file_get_contents($paths['certPath']);
        }

        return $result;
    }

    private function loadPemPaths($ruta_firma) {
        $pathInfo = pathinfo($ruta_firma);
        $result = array(
            'keyPath' => null,
            'certPath' => null
        );

        if (! empty($pathInfo['dirname']) && ! empty($pathInfo['filename'])) {
            $result['keyPath'] = $pathInfo['dirname'] . DIRECTORY_SEPARATOR . $pathInfo['filename'] . '.key';
            $result['certPath'] = $pathInfo['dirname'] . DIRECTORY_SEPARATOR . $pathInfo['filename'] . '.crt';
        }

        return $result;
    }
}
?>
