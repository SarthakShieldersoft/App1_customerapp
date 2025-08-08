//
//  Cipher.m
//  Stashfin
//
//  Created by Mac on 21/08/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

#import "Cipher.h"
#import <CommonCrypto/CommonCrypto.h>


@implementation Cipher


+ (NSString *)getRandomNumberString:(NSInteger)length
{
    NSMutableString *returnString = [NSMutableString stringWithCapacity:length];

    NSString *numbers = @"1234567890";

    // First number cannot be 0
    [returnString appendFormat:@"%C", [numbers characterAtIndex:(arc4random() % ([numbers length]-1))+1]];

    for (int i = 1; i < length; i++) {
        [returnString appendFormat:@"%C", [numbers characterAtIndex:arc4random() % [numbers length]]];
    }

    return returnString;
}

+ (NSString *)sha1:(NSString*)input
{
    const char *cstr = [input cStringUsingEncoding:NSUTF8StringEncoding];
    NSData *data = [NSData dataWithBytes:cstr length:input.length];
    
    uint8_t digest[CC_SHA1_DIGEST_LENGTH];
    
    CC_SHA1(data.bytes, (unsigned int)data.length, digest);
    
    NSMutableString* output = [NSMutableString stringWithCapacity:CC_SHA1_DIGEST_LENGTH * 2];
    
    for(int i = 0; i < CC_SHA1_DIGEST_LENGTH; i++)
        [output appendFormat:@"%02x", digest[i]];
    
    return output;
}

+ (NSString *)sha256:(NSString *)input
{
    const char* str = [input UTF8String];
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(str, (CC_LONG)strlen(str), digest);
    
    NSMutableString *ret = [NSMutableString stringWithCapacity:CC_SHA256_DIGEST_LENGTH*2];
    for(int i = 0; i<CC_SHA256_DIGEST_LENGTH; i++)
    {
        [ret appendFormat:@"%02x",digest[i]];
    }
    return ret;
}

+ (NSString *)sha512:(NSString *)input
{
    const char *cstr = [input cStringUsingEncoding:NSUTF8StringEncoding];
    NSData *data = [NSData dataWithBytes:cstr length:input.length];
    uint8_t digest[CC_SHA512_DIGEST_LENGTH];
    CC_SHA512(data.bytes, (CC_LONG)data.length, digest);
    
    NSMutableString* output = [NSMutableString  stringWithCapacity:CC_SHA512_DIGEST_LENGTH * 2];
    for(int i = 0; i < CC_SHA512_DIGEST_LENGTH; i++)
        [output appendFormat:@"%02x", digest[i]];

    return output;
}

+ (NSData *)decodeBase64String:(NSString *)base64String {
    return [[NSData alloc] initWithBase64EncodedString:base64String options:0];
}

+ (NSString *)encryptPlainString:(NSString *)string {
    
    NSString *aesKey = [self fixKey:[self sha512:@"c67a0844433cd8f543373638fe9372835f0131935e3b4936a3a393aa19aa0bd6"]];
    NSString *IV = [self getRandomNumberString:16];
    NSData *data = [string dataUsingEncoding:NSUTF8StringEncoding];
    
    char keyPtr[kCCKeySizeAES128 + 1];
    bzero(keyPtr, sizeof(keyPtr));
    [aesKey getCString:keyPtr maxLength:sizeof(keyPtr) encoding:NSUTF8StringEncoding];
    
    // IV
    char ivPtr[kCCBlockSizeAES128 + 1];
    bzero(ivPtr, sizeof(ivPtr));
    [IV getCString:ivPtr maxLength:sizeof(ivPtr) encoding:NSUTF8StringEncoding];
    
    size_t bufferSize = [data length] + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    
    size_t numBytesEncrypted = 0;
    
    CCCryptorStatus cryptorStatus = CCCrypt(kCCEncrypt,
                                            kCCAlgorithmAES128,
                                            kCCOptionPKCS7Padding,
                                            keyPtr,
                                            kCCKeySizeAES128,
                                            ivPtr,
                                            [data bytes],
                                            [data length],
                                            buffer,
                                            bufferSize,
                                            &numBytesEncrypted);
    
    if(cryptorStatus == kCCSuccess){
        NSData *dataOut = [NSData dataWithBytesNoCopy:buffer length:numBytesEncrypted];
        
        NSString *encryptedDataInBase64 = [self base64StringWithTriming:dataOut];
        
        NSString *ivInBase64 = [self base64StringWithTriming:[IV dataUsingEncoding:NSUTF8StringEncoding]];

        return [NSString stringWithFormat:@"%@:%@", encryptedDataInBase64, ivInBase64];
    }
    else {
        return @"";
    }
}

+ (NSString *)base64StringWithTriming:(NSData *)data {
    return [[[data base64EncodedStringWithOptions:0] stringByReplacingOccurrencesOfString:@"==" withString:@""] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
}

+ (NSString *)fixKey:(NSString *)key {
    
    NSUInteger CIPHER_KEY_LEN = 16;
    
    if (key.length < CIPHER_KEY_LEN) {
        NSUInteger numPad = CIPHER_KEY_LEN - key.length;
        
        for (int i = 0; i < numPad; i++) {
            [key stringByAppendingString:@"0"]; // 0 pad to len 16 bytes
        }

        return key;
    }
    if (key.length > CIPHER_KEY_LEN) {
        return [key substringToIndex:CIPHER_KEY_LEN]; // truncate to 16 bytes
    }

    return key;
}


@end
