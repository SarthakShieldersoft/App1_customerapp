//
//  Cipher.h
//  Stashfin
//
//  Created by Mac on 21/08/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface Cipher : NSObject

+ (NSString *)getRandomNumberString:(NSInteger)length;
+ (NSString *)sha1:(NSString*)input;
+ (NSString *)sha256:(NSString *)input;
+ (NSString *)sha512:(NSString *)input;
+ (NSData *)decodeBase64String:(NSString *)base64String;
+ (NSString *)encryptPlainString:(NSString *)string;


@end

NS_ASSUME_NONNULL_END
